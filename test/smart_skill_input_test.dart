import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttertrabalhaki/models/skill_suggestion.dart';
import 'package:fluttertrabalhaki/widgets/smart_skill_input.dart';

void main() {
  testWidgets('SmartSkillInput displays synonym link and adds canonical skill on tap', (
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
            searchSkills: (q) async {
              if (q.toLowerCase() == 'js') {
                return const [
                  SkillSuggestion(
                    id: 3,
                    canonicalName: 'JavaScript',
                    category: 'TECH',
                    usageCount: 10,
                    matchedAlias: 'JS',
                    matchType: 'ALIAS_EXACT',
                  ),
                ];
              }
              return const [];
            },
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'JS');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('JS → vinculado a JavaScript'), findsOneWidget);

    await tester.tap(find.text('JS → vinculado a JavaScript'));
    await tester.pumpAndSettle();

    expect(added, ['JavaScript']);
  });

  testWidgets('SmartSkillInput allows creating a new skill freely on submit', (
    tester,
  ) async {
    final added = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartSkillInput(
            selectedSkills: const ['Flutter'],
            onAddSkill: added.add,
            onRemoveSkill: (_) {},
            searchSkills: (_) async => const [],
          ),
        ),
      ),
    );

    expect(find.text('Flutter'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Observabilidade');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Criar competência "Observabilidade"'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(added, ['Observabilidade']);
  });

  testWidgets('SmartSkillInputController commits pending comma-separated skills on save', (
    tester,
  ) async {
    final added = <String>[];
    final controller = SmartSkillInputController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartSkillInput(
            controller: controller,
            selectedSkills: const ['Flutter'],
            onAddSkill: added.add,
            onRemoveSkill: (_) {},
            searchSkills: (_) async => const [],
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'GraphQL, Docker');
    await tester.pump();

    final committed = controller.commitPending();
    await tester.pumpAndSettle();

    expect(committed, ['GraphQL', 'Docker']);
    expect(added, ['GraphQL', 'Docker']);
  });
}
