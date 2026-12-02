import 'package:best_mobile_app_tb/data/learning/lessons_data.dart';
import 'package:best_mobile_app_tb/features/learning/screens/quiz_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lesson = LessonsData.byId(LessonIds.budget)!;
  final question = lesson.quiz.first;
  for (final index in [question.correctIndex, 0]) {
    testWidgets('квиз прокручивается после ответа ${question.options[index]}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.3)),
            child: child!,
          ),
          home: QuizScreen(lesson: lesson),
        ),
      );

      final answer = find.text(question.options[index]);
      await tester.ensureVisible(answer);
      await tester.tap(answer);
      await tester.pumpAndSettle();

      final explanation = find.text(question.explanation);
      await tester.scrollUntilVisible(explanation, 120);
      expect(explanation.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Следующий вопрос'));
      await tester.pumpAndSettle();
      expect(find.text(lesson.quiz[1].question).hitTestable(), findsOneWidget);
    });
  }
}
