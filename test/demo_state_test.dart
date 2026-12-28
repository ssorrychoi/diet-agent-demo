import 'package:flutter_test/flutter_test.dart';
import 'package:foodqr_demo/demo_state.dart';
import 'package:foodqr_demo/meal.dart';

Meal meal(DemoState state, String id) =>
    state.meals.firstWhere((meal) => meal.id == id);

List<int> counts(DemoState state) => [
  for (final status in MealStatus.values) state.withStatus(status).length,
];

void main() {
  late DemoState state;
  setUp(() => state = DemoState());
  tearDown(() => state.dispose());

  test('처음에는 할 일 4건, 기다림 2건, 보냄 4건이고 첫 할 일이 열려 있다', () {
    expect(counts(state), [4, 2, 4]);
    expect(state.selected.task, ManagerTask.byName);
    expect(state.nextTask, ManagerTask.byName);
  });

  test('맛군밤을 등록하면 기다리던 다른 회원의 식단도 함께 끝난다', () {
    state.registerByName();
    expect(counts(state), [3, 1, 6]);
    expect(meal(state, 'chestnut').totalKcal, closeTo(533.3, 0.001));
    expect(meal(state, 'chestnut-again').status, MealStatus.sent);
  });

  test('이름을 물으면 그 식단은 보낸 것이 아니라 기다리는 중이 된다', () {
    state.askMemberForName();
    expect(meal(state, 'label').status, MealStatus.waiting);
    expect(state.isDone(ManagerTask.byValues), isTrue);
  });

  test('양을 절반으로 고치면 합계가 바뀐다', () {
    expect(meal(state, 'photo').totalKcal, closeTo(607.8, 0.001));
    state.setHalfRice(true);
    expect(meal(state, 'photo').totalKcal, closeTo(433.5, 0.001));
    state.setHalfStew(true);
    expect(meal(state, 'photo').totalKcal, closeTo(311.5, 0.001));
  });

  test('네 값을 모두 적어야 등록된다', () {
    state.setEntry(const ManualEntry(kcal: 300, carbohydrate: 40));
    state.registerEntry();
    expect(state.isDone(ManagerTask.notFound), isFalse);
    state.setEntry(
      const ManualEntry(kcal: 300, carbohydrate: 40, protein: 5, fat: 13),
    );
    state.registerEntry();
    expect(meal(state, 'chips').totalKcal, 300);
  });

  test('네 건을 끝내면 끝 화면이 되고 다시 하면 처음으로 돌아간다', () {
    state
      ..registerByName()
      ..registerByValues()
      ..confirmAmount()
      ..answerUnknown();
    expect(state.isFinished, isTrue);
    expect(state.nextTask, isNull);
    expect(counts(state), [0, 1, 9]);
    state.startTutorial();
    expect(state.isFinished, isFalse);
    expect(counts(state), [4, 2, 4]);
  });

  test('튜토리얼은 단계마다 넘어가고, 매니저가 할 일은 건너뛸 수 없다', () {
    expect(state.view, DemoView.intro);
    state.startTutorial();
    expect(state.view, DemoView.tutorial);
    state
      ..nextStep()
      ..nextStep();
    expect(state.step, TutorialStep.action);
    state.nextStep();
    expect(state.step, TutorialStep.action);
    state.registerByName();
    expect(state.step, TutorialStep.result);
    state.nextStep();
    expect(state.selected.task, ManagerTask.byValues);
    expect(state.step, TutorialStep.submitted);
  });

  test('검산은 10 kcal과 10% 가운데 큰 쪽까지 허용한다', () {
    expect(caloriesMatch(50, 60), isTrue);
    expect(caloriesMatch(50, 61), isFalse);
    expect(caloriesMatch(300, 330), isTrue);
    expect(caloriesMatch(300, 331), isFalse);
  });

  test('실제 기록이 있는 식단은 웹검색을 하는 세 건뿐이고, 음식 사진은 예시다', () {
    final recorded = [
      for (final meal in state.meals)
        if (meal.steps.any((step) => step.recorded)) meal,
    ];
    expect(
      [for (final meal in recorded) meal.id],
      ['chestnut', 'label', 'chips'],
    );
    expect(recorded.every((meal) => meal.runInfo.isNotEmpty), isTrue);
    expect(meal(state, 'photo').isExample, isTrue);
  });

  test('숫자는 필요할 때만 소수 첫째 자리를 쓴다', () {
    expect(formatNumber(174.3), '174.3');
    expect(formatNumber(244), '244');
  });
}
