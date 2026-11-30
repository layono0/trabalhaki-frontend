import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttertrabalhaki/models/job.dart';
import 'package:fluttertrabalhaki/screens/tabs/chat_view.dart';
import 'package:fluttertrabalhaki/services/api_service.dart';
import 'package:fluttertrabalhaki/utils/profanity_filter.dart';
import 'package:fluttertrabalhaki/widgets/smart_skill_input.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('containsProfanity detects evasions and preserves whitelist words', () {
    expect(containsProfanity('merda'), isTrue);
    expect(containsProfanity('p.u.t.a'), isTrue);
    expect(containsProfanity('c@r@lh0'), isTrue);
    expect(containsProfanity('merdaaaa'), isTrue);
    expect(containsProfanity('f u c k'), isTrue);
    expect(containsProfanity('vai se foder'), isTrue);

    expect(containsProfanity('computador'), isFalse);
    expect(containsProfanity('análise de dados'), isFalse);
    expect(containsProfanity('assistente administrativo'), isFalse);
    expect(containsProfanity('classificação e especialista'), isFalse);
    expect(containsProfanity('documentação técnica em Curitiba'), isFalse);
  });

  testWidgets('SmartSkillInput displays errorText and keeps input on profanity', (
    tester,
  ) async {
    final added = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartSkillInput(
            selectedSkills: const [],
            onAddSkill: added.add,
            onRemoveSkill: (_) {},
            searchSkills: (_) async => const [],
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'p.u.t.a');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(
      find.textContaining('Conteúdo inadequado detectado no campo competência'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'p.u.t.a',
    );
    expect(added, isEmpty);
  });

  testWidgets('ChatView displays PROFANITY_DETECTED message from API and keeps draft', (
    tester,
  ) async {
    final api = ApiService.withClient(
      MockClient((request) async {
        if (request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'status': 400,
              'code': 'PROFANITY_DETECTED',
              'message':
                  'Conteúdo inadequado detectado no campo mensagem. Por favor, utilize linguagem profissional.',
            }),
            400,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({
            'messages': [
              {
                'id': 'm0',
                'content': 'Olá! Podemos conversar?',
                'sender': 'company',
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    const match = MatchItem(
      id: 'm1',
      jobId: '42',
      title: 'Flutter',
      company: 'Empresa',
      logo: '',
      date: 'Hoje',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChatView(match: match, api: api, onBack: () {}),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Texto rejeitado pelo backend');
    await tester.tap(find.byTooltip('Enviar mensagem'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Conteúdo inadequado detectado no campo mensagem'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Texto rejeitado pelo backend',
    );
    await tester.pumpWidget(const SizedBox());
  });
}
