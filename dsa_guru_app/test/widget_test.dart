import 'package:dsa_guru_app/data/models/question.dart';
import 'package:dsa_guru_app/features/practice/widgets/question_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const question = Question(
    type: QuestionType.mcq,
    prompt: 'What is array access complexity?',
    explanation: 'Arrays compute the address directly, so access is O(1).',
    options: ['O(1)', 'O(n)', 'O(log n)'],
    correctIndex: 0,
  );

  Widget host(ValueChanged<bool> onAnswered) => MaterialApp(
        home: Scaffold(
          body: QuestionView(question: question, onAnswered: onAnswered),
        ),
      );

  testWidgets('correct choice reports true and shows explanation',
      (tester) async {
    bool? answered;
    await tester.pumpWidget(host((c) => answered = c));
    await tester.pumpAndSettle();

    expect(find.text('O(1)'), findsOneWidget);
    expect(find.textContaining('access is O(1)'), findsNothing);

    await tester.tap(find.text('O(1)'));
    await tester.pumpAndSettle();

    expect(answered, isTrue);
    expect(find.textContaining('access is O(1)'), findsOneWidget);
  });

  testWidgets('wrong choice reports false', (tester) async {
    bool? answered;
    await tester.pumpWidget(host((c) => answered = c));
    await tester.pumpAndSettle();

    await tester.tap(find.text('O(n)'));
    await tester.pumpAndSettle();

    expect(answered, isFalse);
  });
}
