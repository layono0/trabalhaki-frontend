import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/call_signal.dart';

enum CallStateStatus { idle, outgoing, incoming, connecting, active }

class WebRtcCallService extends ChangeNotifier {
  static const Map<String, dynamic> _iceConfig = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
    ],
  };

  final int? currentUserId;
  final String remoteName;
  final bool Function(CallSignal signal) sendSignal;

  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  CallStateStatus _status = CallStateStatus.idle;
  String _callType = 'VIDEO';
  String? _callId;
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _isSpeakerOn = true;
  int _durationSeconds = 0;
  String? _mediaWarning;

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  Timer? _durationTimer;
  bool _renderersInitialized = false;

  CallStateStatus get status => _status;
  String get callType => _callType;
  String? get callId => _callId;
  bool get isMuted => _isMuted;
  bool get isCameraOff => _isCameraOff;
  bool get isSpeakerOn => _isSpeakerOn;
  int get durationSeconds => _durationSeconds;
  String? get mediaWarning => _mediaWarning;

  WebRtcCallService({
    required this.currentUserId,
    required this.remoteName,
    required this.sendSignal,
  });

  Future<void> _ensureRenderers() async {
    if (_renderersInitialized) return;
    await localRenderer.initialize();
    await remoteRenderer.initialize();
    _renderersInitialized = true;
  }

  Future<void> _requestPermissions(String callType) async {
    if (kIsWeb) return;
    try {
      await Permission.microphone.request();
      if (callType == 'VIDEO') {
        await Permission.camera.request();
      }
    } catch (_) {}
  }

  Future<MediaStream?> _acquireStream(String callType) async {
    await _ensureRenderers();
    await _requestPermissions(callType);
    try {
      final stream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': callType == 'VIDEO'
            ? {'facingMode': 'user'}
            : false,
      });
      _localStream = stream;
      localRenderer.srcObject = stream;
      _isCameraOff = callType != 'VIDEO';
      return stream;
    } catch (_) {
      if (callType == 'VIDEO') {
        try {
          final audioOnly = await navigator.mediaDevices.getUserMedia({
            'audio': true,
            'video': false,
          });
          _localStream = audioOnly;
          localRenderer.srcObject = audioOnly;
          _isCameraOff = true;
          _mediaWarning = 'Câmera indisponível; chamada iniciada apenas com áudio.';
          return audioOnly;
        } catch (_) {}
      }
      _mediaWarning = 'Microfone/câmera indisponíveis neste dispositivo.';
      return null;
    }
  }

  Future<RTCPeerConnection?> _createPeer(String activeCallId, String activeCallType) async {
    final pc = await createPeerConnection(_iceConfig);
    if (_localStream != null) {
      for (final track in _localStream!.getTracks()) {
        await pc.addTrack(track, _localStream!);
      }
    }
    pc.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        remoteRenderer.srcObject = event.streams.first;
        notifyListeners();
      }
    };
    pc.onIceCandidate = (candidate) {
      if (candidate.candidate != null) {
        sendSignal(
          CallSignal(
            type: 'ICE_CANDIDATE',
            callType: activeCallType,
            callId: activeCallId,
            candidate: candidate.candidate,
            sdpMid: candidate.sdpMid,
            sdpMLineIndex: candidate.sdpMLineIndex,
          ),
        );
      }
    };
    pc.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        _setActive();
      }
    };
    _peerConnection = pc;
    return pc;
  }

  void _setActive() {
    _status = CallStateStatus.active;
    _durationTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      _durationSeconds++;
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> startCall(String callType) async {
    _callId = 'call-${DateTime.now().millisecondsSinceEpoch}';
    _callType = callType;
    _mediaWarning = null;
    _status = CallStateStatus.outgoing;
    notifyListeners();

    await _acquireStream(callType);
    sendSignal(
      CallSignal(
        type: 'CALL_INVITE',
        callType: callType,
        callId: _callId!,
      ),
    );
    notifyListeners();
  }

  Future<void> acceptCall() async {
    if (_callId == null) return;
    _status = CallStateStatus.connecting;
    notifyListeners();

    await _acquireStream(_callType);
    await _createPeer(_callId!, _callType);
    sendSignal(
      CallSignal(
        type: 'CALL_ACCEPT',
        callType: _callType,
        callId: _callId!,
      ),
    );
  }

  void rejectCall() {
    if (_callId != null) {
      sendSignal(
        CallSignal(
          type: 'CALL_REJECT',
          callType: _callType,
          callId: _callId!,
        ),
      );
    }
    _cleanup();
  }

  void endCall() {
    if (_callId != null) {
      sendSignal(
        CallSignal(
          type: 'CALL_END',
          callType: _callType,
          callId: _callId!,
          durationSeconds: _durationSeconds,
        ),
      );
    }
    _cleanup();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    if (_localStream != null) {
      for (final track in _localStream!.getAudioTracks()) {
        track.enabled = !_isMuted;
      }
    }
    if (_callId != null) {
      sendSignal(
        CallSignal(
          type: 'TOGGLE_MEDIA',
          callType: _callType,
          callId: _callId!,
          audioEnabled: !_isMuted,
          videoEnabled: !_isCameraOff,
        ),
      );
    }
    notifyListeners();
  }

  void toggleCamera() {
    _isCameraOff = !_isCameraOff;
    if (_localStream != null) {
      for (final track in _localStream!.getVideoTracks()) {
        track.enabled = !_isCameraOff;
      }
    }
    if (_callId != null) {
      sendSignal(
        CallSignal(
          type: 'TOGGLE_MEDIA',
          callType: _callType,
          callId: _callId!,
          audioEnabled: !_isMuted,
          videoEnabled: !_isCameraOff,
        ),
      );
    }
    notifyListeners();
  }

  Future<void> switchCamera() async {
    final videoTracks = _localStream?.getVideoTracks();
    if (videoTracks != null && videoTracks.isNotEmpty) {
      await Helper.switchCamera(videoTracks.first);
    }
  }

  Future<void> toggleSpeaker() async {
    _isSpeakerOn = !_isSpeakerOn;
    try {
      await Helper.setSpeakerphoneOn(_isSpeakerOn);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> handleSignal(CallSignal signal) async {
    if (currentUserId != null && signal.senderId == currentUserId) {
      return;
    }

    switch (signal.type) {
      case 'CALL_INVITE':
        if (_callId != null) return;
        _callId = signal.callId;
        _callType = signal.callType;
        _mediaWarning = null;
        _status = CallStateStatus.incoming;
        notifyListeners();
        break;
      case 'CALL_ACCEPT':
        if (signal.callId != _callId) return;
        _setActive();
        final pc = await _createPeer(signal.callId, _callType);
        if (pc != null) {
          final offer = await pc.createOffer();
          await pc.setLocalDescription(offer);
          sendSignal(
            CallSignal(
              type: 'WEBRTC_OFFER',
              callType: _callType,
              callId: signal.callId,
              sdp: offer.sdp,
              sdpType: offer.type,
            ),
          );
        }
        break;
      case 'WEBRTC_OFFER':
        if (signal.callId != _callId || signal.sdp == null) return;
        final pc = _peerConnection ?? await _createPeer(signal.callId, _callType);
        if (pc != null) {
          await pc.setRemoteDescription(
            RTCSessionDescription(signal.sdp, signal.sdpType ?? 'offer'),
          );
          final answer = await pc.createAnswer();
          await pc.setLocalDescription(answer);
          _setActive();
          sendSignal(
            CallSignal(
              type: 'WEBRTC_ANSWER',
              callType: _callType,
              callId: signal.callId,
              sdp: answer.sdp,
              sdpType: answer.type,
            ),
          );
        }
        break;
      case 'WEBRTC_ANSWER':
        if (signal.callId != _callId || signal.sdp == null || _peerConnection == null) {
          return;
        }
        await _peerConnection!.setRemoteDescription(
          RTCSessionDescription(signal.sdp, signal.sdpType ?? 'answer'),
        );
        _setActive();
        break;
      case 'ICE_CANDIDATE':
        if (signal.callId != _callId || signal.candidate == null || _peerConnection == null) {
          return;
        }
        try {
          await _peerConnection!.addCandidate(
            RTCIceCandidate(
              signal.candidate,
              signal.sdpMid,
              signal.sdpMLineIndex,
            ),
          );
        } catch (_) {}
        break;
      case 'CALL_REJECT':
      case 'CALL_END':
        if (signal.callId == _callId) {
          _cleanup();
        }
        break;
    }
  }

  void _cleanup() {
    _durationTimer?.cancel();
    _durationTimer = null;
    _localStream?.getTracks().forEach((t) => t.stop());
    _localStream?.dispose();
    _localStream = null;
    _peerConnection?.close();
    _peerConnection = null;
    if (_renderersInitialized) {
      localRenderer.srcObject = null;
      remoteRenderer.srcObject = null;
    }
    _callId = null;
    _durationSeconds = 0;
    _isMuted = false;
    _isCameraOff = false;
    _mediaWarning = null;
    _status = CallStateStatus.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _cleanup();
    if (_renderersInitialized) {
      localRenderer.dispose();
      remoteRenderer.dispose();
    }
    super.dispose();
  }
}
