enum MealStatus { todo, waiting, sent }

/// 면접관이 매니저가 되어 처리하는 네 가지 일. 순서가 곧 안내 순서다.
enum ManagerTask {
  byName('이름으로 찾기'),
  byValues('값으로 찾기'),
  amount('먹은 양 확인'),
  notFound('찾지 못한 값');

  const ManagerTask(this.label);

  final String label;
}

enum Submission { text, labelPhoto, foodPhoto }

/// agent: 도구를 쓴 단계, decision: 다음 행동을 고른 단계, person: 사람에게 넘긴 단계.
enum StepKind { agent, decision, person }

class AgentStep {
  const AgentStep(
    this.tool,
    this.result, {
    this.reason,
    this.kind = StepKind.agent,
    this.recorded = false,
    this.details = const [],
  });

  /// AI를 실제로 실행한 기록에서 옮긴 단계.
  const AgentStep.recorded(this.tool, this.result, {this.details = const []})
    : reason = null,
      kind = StepKind.agent,
      recorded = true;

  final String tool;
  final String result;
  final String? reason;
  final StepKind kind;
  final bool recorded;

  /// 검색어나 연 페이지처럼 기록에 남은 것.
  final List<String> details;
}

class Food {
  const Food(this.name, this.amount, this.kcal);

  final String name;
  final String amount;
  final double kcal;
}

class Meal {
  const Meal({
    required this.id,
    required this.title,
    required this.status,
    required this.steps,
    this.submission = Submission.text,
    this.task,
    this.note = '',
    this.waitingFor = '',
    this.foods = const [],
    this.afterSending = '',
    this.answeredUnknown = false,
    this.runInfo = '',
    this.isExample = false,
  });

  final String id;
  final String title;
  final MealStatus status;
  final List<AgentStep> steps;
  final Submission submission;
  final ManagerTask? task;

  /// 목록에서 제목 아래에 보이는 한 줄.
  final String note;
  final String waitingFor;
  final List<Food> foods;
  final String afterSending;

  /// 칼로리 대신 "찾지 못했다"고 답한 식단.
  final bool answeredUnknown;

  /// 실제 실행 기록의 날짜, 모델, 걸린 시간.
  final String runInfo;

  /// 아직 만들지 않은 기능을 보여주는 식단.
  final bool isExample;

  double get totalKcal => foods.fold(0, (sum, food) => sum + food.kcal);
}

/// 소수 첫째 자리까지 쓰고, 정수면 소수점을 쓰지 않는다.
String formatNumber(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// 탄수화물 4, 단백질 4, 지방 9 kcal/g으로 계산한 열량.
double caloriesFromMacros({
  required double carbohydrate,
  required double protein,
  required double fat,
}) => carbohydrate * 4 + protein * 4 + fat * 9;

/// 서버의 검산 규칙과 같다. 10 kcal과 10% 가운데 큰 쪽까지 차이를 허용한다.
bool caloriesMatch(double stated, double calculated) {
  final tolerance = stated * 0.1 > 10 ? stated * 0.1 : 10.0;
  return (stated - calculated).abs() <= tolerance;
}
