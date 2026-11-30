import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../models/call_signal.dart';
import '../models/job.dart';

class RealtimeChatService {
  final String baseUrl;
  final String accessToken;
  final String matchId;
  final int? currentUserId;
  final void Function(ChatMessage message) onMessage;
  final void Function(String senderName, bool typing, int? senderId) onTyping;
  final void Function(CallSignal signal) onCallSignal;

  StompClient? _client;
  bool _connected = false;

  bool get isConnected => _connected;

  RealtimeChatService({
    required this.baseUrl,
    required this.accessToken,
    required this.matchId,
    required this.currentUserId,
    required this.onMessage,
    required this.onTyping,
    required this.onCallSignal,
  });

  String _buildWsUrl() {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || !uri.hasAuthority) {
      return 'ws://localhost:8080/ws';
    }
    final scheme = uri.scheme == 'https' ? 'wss' : 'ws';
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    return '$scheme://${uri.host}$portPart/ws';
  }

  void connect() {
    if (_client != null) return;
    _client = StompClient(
      config: StompConfig(
        url: _buildWsUrl(),
        stompConnectHeaders: {'Authorization': 'Bearer $accessToken'},
        webSocketConnectHeaders: {'Authorization': 'Bearer $accessToken'},
        reconnectDelay: const Duration(seconds: 3),
        onConnect: (_) {
          _connected = true;
          _client?.subscribe(
            destination: '/topic/matches/$matchId/messages',
            callback: (frame) {
              if (frame.body == null) return;
              try {
                final data = jsonDecode(frame.body!) as Map<String, dynamic>;
                onMessage(
                  ChatMessage.fromJson(data, currentUserId: currentUserId),
                );
              } catch (_) {}
            },
          );
          _client?.subscribe(
            destination: '/topic/matches/$matchId/typing',
            callback: (frame) {
              if (frame.body == null) return;
              try {
                final data = jsonDecode(frame.body!) as Map<String, dynamic>;
                final senderName = data['senderName']?.toString() ?? 'Empresa';
                final typing = data['typing'] == true;
                final senderId = (data['senderId'] as num?)?.toInt();
                onTyping(senderName, typing, senderId);
              } catch (_) {}
            },
          );
          _client?.subscribe(
            destination: '/topic/matches/$matchId/call',
            callback: (frame) {
              if (frame.body == null) return;
              try {
                final data = jsonDecode(frame.body!) as Map<String, dynamic>;
                onCallSignal(CallSignal.fromJson(data));
              } catch (_) {}
            },
          );
        },
        onDisconnect: (_) => _connected = false,
        onWebSocketError: (_) => _connected = false,
        onStompError: (_) => _connected = false,
      ),
    );
    _client!.activate();
  }

  bool sendMessage(String content) {
    if (!_connected || _client == null) return false;
    _client!.send(
      destination: '/app/matches/$matchId/chat',
      body: jsonEncode({'content': content.trim()}),
    );
    return true;
  }

  void sendTyping(bool typing) {
    if (!_connected || _client == null) return;
    _client!.send(
      destination: '/app/matches/$matchId/typing',
      body: jsonEncode({'typing': typing}),
    );
  }

  bool sendCallSignal(CallSignal signal) {
    if (!_connected || _client == null) return false;
    _client!.send(
      destination: '/app/matches/$matchId/call',
      body: jsonEncode(signal.toJson()),
    );
    return true;
  }

  void dispose() {
    _connected = false;
    _client?.deactivate();
    _client = null;
  }
}
