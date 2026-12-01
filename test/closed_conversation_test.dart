import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fluttertrabalhaki/models/job.dart';
import 'package:fluttertrabalhaki/screens/tabs/matches_tab.dart';
import 'package:fluttertrabalhaki/services/api_service.dart';

void main() {
  test('MatchItem parses jobStatus/conversationClosed and ApiService deletes closed conversation', () async {
    String? deletedPath;
    final mockClient = MockClient((request) async {
      if (request.method == 'DELETE' && request.url.path.endsWith('/matches/42/chat')) {
        deletedPath = request.url.path;
        return http.Response('', 204);
      }
      return http.Response(jsonEncode({'message': 'not found'}), 404);
    });

    final match = MatchItem.fromJson({
      'id': 42,
      'jobId': 7,
      'companyName': 'Tech Corp Brasil',
      'jobTitle': 'Dev Backend',
      'processStatus': 'MATCHED',
      'jobStatus': 'CLOSED',
      'conversationClosed': true,
      'createdAt': '2026-10-21T12:00:00',
    });

    expect(match.isClosed, isTrue);
    expect(match.isMessagingBlocked, isTrue);

    final api = ApiService.withClient(mockClient);
    await api.deleteConversation(match.id);
    expect(deletedPath, endsWith('/matches/42/chat'));
  });

  testWidgets('MatchesTab shows delete action on closed conversation and confirms deletion', (
    tester,
  ) async {
    MatchItem? deletedMatch;
    const closedMatch = MatchItem(
      id: '42',
      jobId: '7',
      company: 'Tech Corp Brasil',
      title: 'Vaga Encerrada',
      logo: '',
      date: 'Match recente',
      jobStatus: 'CLOSED',
      conversationClosed: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MatchesTab(
            matches: const [closedMatch],
            onSelectMatch: (_) {},
            onDeleteMatch: (m) async {
              deletedMatch = m;
            },
          ),
        ),
      ),
    );

    expect(find.byTooltip('Excluir conversa encerrada'), findsOneWidget);

    await tester.tap(find.byTooltip('Excluir conversa encerrada'));
    await tester.pumpAndSettle();

    expect(find.text('Excluir conversa encerrada?'), findsOneWidget);
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(deletedMatch?.id, '42');
  });
}
