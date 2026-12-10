import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizup/main.dart';
import 'package:quizup/questions.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('every question has 3 distinct wrong answers', () {
    for (final c in categories) {
      expect(c.questions.length, greaterThanOrEqualTo(questionsPerRound));
      for (final q in c.questions) {
        expect({q.answer, ...q.wrong}.length, 4, reason: q.text);
      }
    }
  });

  testWidgets('play a full round answering correctly', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(QuizUpApp(skipSplash: true, random: Random(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Science'));
    await tester.pumpAndSettle();

    final all = categories.firstWhere((c) => c.name == 'Science').questions;
    for (var i = 0; i < questionsPerRound; i++) {
      // Find which question is showing and tap its answer.
      final q = all.firstWhere((q) => find.text(q.text).evaluate().isNotEmpty);
      await tester.tap(find.text(q.answer));
      await tester.pumpAndSettle();
      await tester.tap(find.text(
          i == questionsPerRound - 1 ? 'See results' : 'Next question'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Perfect score!'), findsOneWidget);
    expect(find.text('10 / 10'), findsOneWidget);
    expect((await Scores.best())['Science'], 10);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Best 10/10'), findsOneWidget);
  });
}
