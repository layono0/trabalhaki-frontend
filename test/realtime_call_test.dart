import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttertrabalhaki/models/call_signal.dart';
import 'package:fluttertrabalhaki/models/job.dart';
import 'package:fluttertrabalhaki/screens/tabs/chat_view.dart';
import 'package:fluttertrabalhaki/services/api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('CallSignal serializes and deserializes WebRTC signaling payloads', () {
    const signal = CallSignal(
      type: 'WEBRTC_OFFER',
      callType: 'VIDEO',
      callId: 'call-123',
      matchId: 10,
      senderId: 1,
      senderName: 'Tech Corp Brasil',
      senderRole: 'COMPANY',
      sdp: 'v=0...',
      sdpType: 'offer',
    );

    final decoded = CallSignal.fromJson(
      jsonDecode(jsonEncode(signal.toJson())) as Map<String, dynamic>,
    );

    expect(decoded.type, 'WEBRTC_OFFER');
    expect(decoded.callType, 'VIDEO');
    expect(decoded.callId, 'call-123');
    expect(decoded.matchId, 10);
    expect(decoded.sdp, 'v=0...');
    expect(decoded.sdpType, 'offer');
  });

  testWidgets(
    'ChatView disables call buttons before first company message and enables after',
    (tester) async {
      const match = MatchItem(
        id: 'm1',
        jobId: '42',
        title: 'Flutter',
        company: 'Tech Corp',
        logo: '',
        date: 'Hoje',
      );

      final emptyApi = ApiService.withClient(
        MockClient((_) async => http.Response(jsonEncode({'messages': []}), 200)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChatView(match: match, api: emptyApi, onBack: () {}),
        ),
      );
      await tester.pumpAndSettle();

      final disabledVoice = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('Chamada de voz'),
          matching: find.byType(IconButton),
        ),
      );
      final disabledVideo = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('Chamada de vídeo'),
          matching: find.byType(IconButton),
        ),
      );
      expect(disabledVoice.onPressed, isNull);
      expect(disabledVideo.onPressed, isNull);
      await tester.pumpWidget(const SizedBox());

      final activeApi = ApiService.withClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'messages': [
                {
                  'id': 'm0',
                  'content': 'Olá! Vamos conversar?',
                  'sender': 'company',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChatView(match: match, api: activeApi, onBack: () {}),
        ),
      );
      await tester.pumpAndSettle();

      final enabledVoice = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('Chamada de voz'),
          matching: find.byType(IconButton),
        ),
      );
      final enabledVideo = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('Chamada de vídeo'),
          matching: find.byType(IconButton),
        ),
      );
      expect(enabledVoice.onPressed, isNotNull);
      expect(enabledVideo.onPressed, isNotNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
