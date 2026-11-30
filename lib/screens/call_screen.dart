import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/webrtc_call_service.dart';
import '../theme/app_theme.dart';

class CallScreen extends StatelessWidget {
  final WebRtcCallService callService;

  const CallScreen({super.key, required this.callService});

  String _formatDuration(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: callService,
      builder: (context, _) {
        if (callService.status == CallStateStatus.idle) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          });
          return const SizedBox.shrink();
        }

        final isVideo = callService.callType == 'VIDEO';
        final statusText = switch (callService.status) {
          CallStateStatus.incoming =>
            isVideo ? 'Chamada de vídeo recebida' : 'Chamada de voz recebida',
          CallStateStatus.outgoing => 'Chamando...',
          CallStateStatus.connecting => 'Conectando mídia...',
          CallStateStatus.active => _formatDuration(callService.durationSeconds),
          CallStateStatus.idle => '',
        };

        return Scaffold(
          backgroundColor: AppColors.ink,
          body: SafeArea(
            child: Stack(
              children: [
                // Remote video or audio avatar stage
                Positioned.fill(
                  child: isVideo && callService.remoteRenderer.srcObject != null
                      ? RTCVideoView(
                          callService.remoteRenderer,
                          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                        )
                      : Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 92,
                                height: 92,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  callService.remoteName.isNotEmpty
                                      ? callService.remoteName[0].toUpperCase()
                                      : 'E',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                callService.remoteName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                statusText,
                                style: const TextStyle(
                                  color: Color(0xFFC2C9E6),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),

                // Top header + optional warning
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Column(
                    children: [
                      if (callService.remoteRenderer.srcObject != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${callService.remoteName} · $statusText',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (callService.mediaWarning != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.warningBg,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: Text(
                            callService.mediaWarning!,
                            style: const TextStyle(
                              color: AppColors.warning,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Floating local preview
                if (isVideo &&
                    !callService.isCameraOff &&
                    callService.localRenderer.srcObject != null)
                  Positioned(
                    right: 16,
                    bottom: 112,
                    width: 110,
                    height: 156,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: RTCVideoView(
                        callService.localRenderer,
                        mirror: true,
                        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      ),
                    ),
                  ),

                // Bottom call controls
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 24,
                  child: callService.status == CallStateStatus.incoming
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            FilledButton.icon(
                              onPressed: callService.rejectCall,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.error,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 14,
                                ),
                              ),
                              icon: const Icon(LucideIcons.phoneOff),
                              label: const Text('Recusar'),
                            ),
                            FilledButton.icon(
                              onPressed: callService.acceptCall,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.secondaryText,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 14,
                                ),
                              ),
                              icon: const Icon(LucideIcons.phone),
                              label: const Text('Aceitar'),
                            ),
                          ],
                        )
                      : Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            _callControlBtn(
                              tooltip: callService.isMuted ? 'Ativar microfone' : 'Mutar microfone',
                              icon: callService.isMuted ? LucideIcons.micOff : LucideIcons.mic,
                              active: callService.isMuted,
                              onPressed: callService.toggleMute,
                            ),
                            if (isVideo) ...[
                              _callControlBtn(
                                tooltip: callService.isCameraOff ? 'Ligar câmera' : 'Desligar câmera',
                                icon: callService.isCameraOff
                                    ? LucideIcons.videoOff
                                    : LucideIcons.video,
                                active: callService.isCameraOff,
                                onPressed: callService.toggleCamera,
                              ),
                              _callControlBtn(
                                tooltip: 'Trocar câmera',
                                icon: LucideIcons.switchCamera,
                                active: false,
                                onPressed: callService.switchCamera,
                              ),
                            ],
                            _callControlBtn(
                              tooltip: 'Viva-voz',
                              icon: LucideIcons.volume2,
                              active: callService.isSpeakerOn,
                              onPressed: callService.toggleSpeaker,
                            ),
                            _callControlBtn(
                              tooltip: 'Encerrar chamada',
                              icon: LucideIcons.phoneOff,
                              danger: true,
                              onPressed: callService.endCall,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _callControlBtn({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
    bool active = false,
    bool danger = false,
  }) {
    final bg = danger
        ? AppColors.error
        : active
            ? AppColors.primary
            : Colors.white12;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        minimumSize: const Size(52, 52),
      ),
      icon: Icon(icon, size: 22),
    );
  }
}
