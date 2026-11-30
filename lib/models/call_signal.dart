class CallSignal {
  final String type;
  final String callType;
  final String callId;
  final int? matchId;
  final int? senderId;
  final String? senderName;
  final String? senderRole;
  final String? sdp;
  final String? sdpType;
  final String? candidate;
  final String? sdpMid;
  final int? sdpMLineIndex;
  final bool? audioEnabled;
  final bool? videoEnabled;
  final int? durationSeconds;

  const CallSignal({
    required this.type,
    required this.callType,
    required this.callId,
    this.matchId,
    this.senderId,
    this.senderName,
    this.senderRole,
    this.sdp,
    this.sdpType,
    this.candidate,
    this.sdpMid,
    this.sdpMLineIndex,
    this.audioEnabled,
    this.videoEnabled,
    this.durationSeconds,
  });

  factory CallSignal.fromJson(Map<String, dynamic> json) {
    return CallSignal(
      type: json['type']?.toString() ?? '',
      callType: json['callType']?.toString() ?? 'VIDEO',
      callId: json['callId']?.toString() ?? '',
      matchId: (json['matchId'] as num?)?.toInt(),
      senderId: (json['senderId'] as num?)?.toInt(),
      senderName: json['senderName']?.toString(),
      senderRole: json['senderRole']?.toString(),
      sdp: json['sdp']?.toString(),
      sdpType: json['sdpType']?.toString(),
      candidate: json['candidate']?.toString(),
      sdpMid: json['sdpMid']?.toString(),
      sdpMLineIndex: (json['sdpMLineIndex'] as num?)?.toInt(),
      audioEnabled: json['audioEnabled'] as bool?,
      videoEnabled: json['videoEnabled'] as bool?,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'callType': callType,
      'callId': callId,
      if (matchId != null) 'matchId': matchId,
      if (senderId != null) 'senderId': senderId,
      if (senderName != null) 'senderName': senderName,
      if (senderRole != null) 'senderRole': senderRole,
      if (sdp != null) 'sdp': sdp,
      if (sdpType != null) 'sdpType': sdpType,
      if (candidate != null) 'candidate': candidate,
      if (sdpMid != null) 'sdpMid': sdpMid,
      if (sdpMLineIndex != null) 'sdpMLineIndex': sdpMLineIndex,
      if (audioEnabled != null) 'audioEnabled': audioEnabled,
      if (videoEnabled != null) 'videoEnabled': videoEnabled,
      if (durationSeconds != null) 'durationSeconds': durationSeconds,
    };
  }
}
