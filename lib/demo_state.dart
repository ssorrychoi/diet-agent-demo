import 'package:flutter/foundation.dart';

import 'meal.dart';

/// 찾지 못한 값을 매니저가 직접 적은 것.
class ManualEntry {
  const ManualEntry({this.kcal, this.carbohydrate, this.protein, this.fat});

  final double? kcal;
  final double? carbohydrate;
  final double? protein;
  final double? fat;

  double? get calculatedKcal {
    final (c, p, f) = (carbohydrate, protein, fat);
    if (c == null || p == null || f == null) return null;
    return caloriesFromMacros(carbohydrate: c, protein: p, fat: f);
  }

  bool get isComplete => (kcal ?? 0) > 0 && calculatedKcal != null;
}

/// 보고 있는 화면.
enum DemoView { intro, tutorial, inbox }

/// 튜토리얼에서 식단 한 건을 처리하는 순서.
enum TutorialStep { submitted, agent, action, result }

/// 저장한 결과로 움직이는 데모의 상태. 서버나 AI를 부르지 않는다.
class DemoState extends ChangeNotifier {
  final Set<ManagerTask> _done = {};
  String _selectedId = _bam;
  bool _askedName = false;
  bool _answeredUnknown = false;
  bool _halfRice = false;
  bool _halfStew = false;
  ManualEntry _entry = const ManualEntry();

  DemoView _view = DemoView.intro;
  TutorialStep _step = TutorialStep.submitted;

  static const _bam = 'chestnut';

  DemoView get view => _view;
  TutorialStep get step => _step;

  bool get halfRice => _halfRice;
  bool get halfStew => _halfStew;
  ManualEntry get entry => _entry;
  bool get askedName => _askedName;

  Meal get selected => meals.firstWhere((meal) => meal.id == _selectedId);
  bool isDone(ManagerTask task) => _done.contains(task);
  bool get isFinished => _done.length == ManagerTask.values.length;

  List<Meal> withStatus(MealStatus status) => [
    for (final meal in meals)
      if (meal.status == status) meal,
  ];

  /// 아직 끝내지 않은 첫 번째 할 일.
  ManagerTask? get nextTask {
    for (final task in ManagerTask.values) {
      if (!isDone(task)) return task;
    }
    return null;
  }

  void select(String id) {
    _selectedId = id;
    notifyListeners();
  }

  void openTask(ManagerTask task) =>
      select(meals.firstWhere((meal) => meal.task == task).id);

  void registerByName() => _finish(ManagerTask.byName);

  void registerByValues() => _finish(ManagerTask.byValues);

  void askMemberForName() {
    _askedName = true;
    _finish(ManagerTask.byValues);
  }

  void setHalfRice(bool half) {
    _halfRice = half;
    notifyListeners();
  }

  void setHalfStew(bool half) {
    _halfStew = half;
    notifyListeners();
  }

  void confirmAmount() => _finish(ManagerTask.amount);

  void setEntry(ManualEntry entry) {
    _entry = entry;
    notifyListeners();
  }

  void registerEntry() {
    if (_entry.isComplete) _finish(ManagerTask.notFound);
  }

  void answerUnknown() {
    _answeredUnknown = true;
    _finish(ManagerTask.notFound);
  }

  void startTutorial() {
    _reset();
    _view = DemoView.tutorial;
    notifyListeners();
  }

  /// 설명을 읽고 다음으로 넘어간다. 매니저가 할 일은 [TutorialStep.action]의
  /// 단추로만 끝나므로 여기서 건너뛸 수 없다.
  void nextStep() {
    switch (_step) {
      case TutorialStep.submitted:
        _step = TutorialStep.agent;
      case TutorialStep.agent:
        _step = TutorialStep.action;
      case TutorialStep.action:
        return;
      case TutorialStep.result:
        final next = nextTask;
        if (next == null) {
          _view = DemoView.inbox;
        } else {
          _step = TutorialStep.submitted;
          _selectedId = meals.firstWhere((meal) => meal.task == next).id;
        }
    }
    notifyListeners();
  }

  void openInbox() {
    _view = DemoView.inbox;
    notifyListeners();
  }

  void _reset() {
    _done.clear();
    _selectedId = _bam;
    _askedName = false;
    _answeredUnknown = false;
    _halfRice = false;
    _halfStew = false;
    _entry = const ManualEntry();
    _step = TutorialStep.submitted;
  }

  void _finish(ManagerTask task) {
    _done.add(task);
    _step = TutorialStep.result;
    notifyListeners();
  }

  MealStatus _taskStatus(ManagerTask task) =>
      isDone(task) ? MealStatus.sent : MealStatus.todo;

  static AgentStep _split(int count) => AgentStep('글 나누기', '음식 $count개');

  static const _autoSend = AgentStep('결과 보내기', '음식이 모두 DB에 있어 바로 보냄');
  static const _chestnut = Food('CJ 맛군밤', '1봉지 60 g', 115);
  static const _stew = Food('김치찌개', '1인분 400 g', 244);
  static const _halfBowl = Food('밥', '반 공기 105 g', 174.3);

  AgentStep _handOver(
    ManagerTask task, {
    required String reason,
    required String sent,
  }) => isDone(task)
      ? AgentStep('결과 보내기', sent)
      : AgentStep('매니저에게 넘기기', reason, kind: StepKind.person);

  /// 올라온 식단 10건. 열량은 식약처 자료와 제품 표시값에서 온 것이다.
  List<Meal> get meals => [
    Meal(
      id: _bam,
      title: '점심에 김치찌개랑 밥 반 공기, 후식으로 CJ 맛군밤 한 봉지',
      runInfo: '2026년 12월 28일, Claude Opus 5.6, 12초',
      task: ManagerTask.byName,
      status: _taskStatus(ManagerTask.byName),
      note: '웹에서 찾은 영양정보 확인',
      steps: [
        _split(3),
        const AgentStep('음식 DB 검색', '김치찌개와 밥은 있고 맛군밤은 없음'),
        const AgentStep(
          '다음 행동 정하기',
          '이름으로 웹검색하기로 함',
          reason: '이름은 알고 영양정보를 모름',
          kind: StepKind.decision,
        ),
        const AgentStep.recorded(
          '웹검색 2번',
          '검색할 때마다 결과가 9건씩 나옴',
          details: ['CJ 맛밤 맛군밤 영양정보 kcal', 'CJ제일제당 맛군밤 60g 영양성분 열량'],
        ),
        const AgentStep.recorded(
          '페이지 3개 열기',
          '코스트코와 hanpoom.com의 맛군밤 페이지를 읽음. 나머지 한 곳은 내용이 거의 없었음',
        ),
        const AgentStep.recorded('영양정보 찾기', '코스트코 페이지에서 60 g당 115 kcal를 찾음'),
        const AgentStep.recorded('코드로 확인', 'AI가 답한 값이 그 페이지에 실제로 적혀 있음'),
        const AgentStep('검산', '표시 115 kcal, 계산 116.1 kcal로 통과'),
        _handOver(
          ManagerTask.byName,
          reason: '새 제품은 언제나 사람이 승인함',
          sent: '매니저가 등록해 결과를 보냄',
        ),
      ],
      foods: const [_stew, _halfBowl, _chestnut],
      afterSending: '맛군밤을 기다리던 다른 회원에게도 결과를 보냈습니다.',
    ),
    Meal(
      id: 'label',
      title: '이미지 1장, 영양정보만 있음',
      submission: Submission.labelPhoto,
      runInfo: '2026년 12월 28일, Claude Opus 5.6, 14초',
      task: ManagerTask.byValues,
      status: _askedName
          ? MealStatus.waiting
          : _taskStatus(ManagerTask.byValues),
      note: _askedName ? '회원에게 이름을 묻는 중' : '웹에서 찾은 음식 이름 확인',
      waitingFor: '회원에게 "드신 음식의 이름을 알려 주세요"라고 물었습니다. 답이 오면 에이전트가 이어서 처리합니다.',
      steps: [
        const AgentStep('사진 보기', '영양정보 표만 있고 음식 이름이 없음'),
        const AgentStep('영양정보 표 읽기', '총 110 g, 490 kcal, 나트륨 1,610 mg'),
        const AgentStep(
          '다음 행동 정하기',
          '값으로 웹검색하기로 함',
          reason: '영양정보는 알고 이름을 모름',
          kind: StepKind.decision,
        ),
        const AgentStep.recorded(
          '값으로 웹검색 3번',
          '여러 라면 가운데 농심 육개장 큰사발이 후보로 나옴',
          details: [
            '라면 110g 490kcal 나트륨 1610mg 탄수화물 73g 영양정보',
            '큰사발 용기면 110g 490kcal 나트륨 1,610mg',
            '컵라면 큰컵 110g 490 kcal 지방 18g 포화지방 9g 단백질 9g',
          ],
        ),
        const AgentStep.recorded(
          '후보 이름으로 다시 검색',
          '육개장 큰사발의 판매 페이지를 찾음',
          details: ['농심 육개장 큰사발면 110g 영양정보 콜레스테롤 5mg 미만 490kcal'],
        ),
        const AgentStep.recorded(
          '페이지 2개 열기',
          '코스트코 페이지는 사진과 같고, SSG 페이지는 470 kcal로 다름',
        ),
        const AgentStep.recorded('코드로 확인', '코스트코 페이지의 값이 사진과 모두 같음'),
        if (_askedName)
          const AgentStep('회원에게 묻기', '음식 이름을 기다림', kind: StepKind.person)
        else
          _handOver(
            ManagerTask.byValues,
            reason: '값으로 찾은 이름은 언제나 사람이 봄',
            sent: '매니저가 확인한 제품으로 보냄',
          ),
      ],
      foods: const [Food('농심 육개장 큰사발', '1개 110 g', 490)],
      afterSending: '이름과 영양정보를 함께 저장해 다음 회원부터 바로 계산합니다.',
    ),
    Meal(
      id: 'photo',
      title: '이미지 1장, 음식 사진',
      submission: Submission.foodPhoto,
      isExample: true,
      task: ManagerTask.amount,
      status: _taskStatus(ManagerTask.amount),
      note: '먹은 양 확인 (예시)',
      steps: [
        const AgentStep('사진 보기', '밥, 배추김치, 붉은 국물 음식'),
        const AgentStep(
          '다음 행동 정하기',
          '회원에게 이름을 물음',
          reason: '이름이 확실하지 않아 추측하지 않음',
          kind: StepKind.decision,
        ),
        const AgentStep('회원 답', '김치찌개'),
        const AgentStep('음식 DB 검색', '3개 모두 있음'),
        const AgentStep('양 어림', '밥 1공기, 배추김치 1접시, 김치찌개 1인분'),
        _handOver(
          ManagerTask.amount,
          reason: '사진으로 어림한 양은 언제나 사람이 봄',
          sent: '매니저가 확인한 양으로 보냄',
        ),
      ],
      foods: [
        _halfRice ? _halfBowl : const Food('밥', '1공기 210 g', 348.6),
        const Food('배추김치', '1접시 40 g', 15.2),
        _halfStew ? const Food('김치찌개', '절반 200 g', 122) : _stew,
      ],
    ),
    Meal(
      id: 'chips',
      title: '농심 포테토칩 매콤까르보맛 55g 한 봉지 먹었어요',
      runInfo: '2026년 12월 28일, Claude Opus 5.6, 23초',
      task: ManagerTask.notFound,
      status: _taskStatus(ManagerTask.notFound),
      note: '영양정보 직접 찾기',
      answeredUnknown: _answeredUnknown,
      steps: [
        _split(1),
        const AgentStep('음식 DB 검색', '없음'),
        const AgentStep(
          '다음 행동 정하기',
          '이름으로 웹검색하기로 함',
          reason: '이름은 알고 영양정보를 모름',
          kind: StepKind.decision,
        ),
        const AgentStep.recorded(
          '웹검색 5번',
          '검색어를 바꿔 가며 찾음',
          details: [
            '농심 포테토칩 매콤까르보맛 55g 영양정보 칼로리',
            '포테토칩 매콤까르보맛 55g 열량 나트륨 탄수화물',
            '포테토칩 매콤까르보맛 영양성분 농심 foodnett 식약처',
            '농심 포테토칩 매콤까르보맛 55g 1봉지 kcal 포화지방 당류 나트륨 mg',
            '농심 포테토칩 매콤까르보 신제품 출시 감자칩 까르보나라 칼로리',
          ],
        ),
        const AgentStep.recorded(
          '페이지 열기',
          '농심몰에서 같은 제품을 찾았지만 영양성분은 "상세정보 참고"라고만 적혀 있음. '
              '농심 브랜드 페이지는 열리지 않음',
        ),
        const AgentStep.recorded('찾지 못했다고 답하기', '칼로리를 추측하지 않고 비워 둠'),
        _handOver(
          ManagerTask.notFound,
          reason: '확실한 값이 없어 비워 둠',
          sent: _answeredUnknown ? '모른다고 답함' : '매니저가 적은 값으로 보냄',
        ),
      ],
      foods: [Food('농심 포테토칩 매콤까르보맛', '1봉지 55 g', _entry.kcal ?? 0)],
      afterSending: '적어 주신 값을 저장해 다음 회원부터 바로 계산합니다.',
    ),
    Meal(
      id: 'pizza',
      title: '저녁에 피자 2조각',
      status: MealStatus.waiting,
      note: '회원에게 양을 묻는 중',
      waitingFor: '회원에게 "피자 2조각이 몇 g쯤인가요?"라고 물었습니다. 답이 오면 에이전트가 이어서 계산하므로 지금은 할 일이 없습니다.',
      steps: [
        _split(1),
        const AgentStep('음식 DB 검색', '피자가 있음'),
        const AgentStep('양 계산', '한 조각의 무게를 알 수 없음'),
        const AgentStep(
          '회원에게 묻기',
          '답을 기다림',
          reason: '모르는 양은 짐작하지 않음',
          kind: StepKind.person,
        ),
      ],
    ),
    Meal(
      id: 'chestnut-again',
      title: '간식으로 CJ 맛군밤 한 봉지',
      status: isDone(ManagerTask.byName) ? MealStatus.sent : MealStatus.waiting,
      note: '같은 제품의 등록을 기다림',
      waitingFor: '다른 회원이 올린 맛군밤이 등록되면 바로 계산해 보냅니다. 같은 제품을 웹에서 다시 찾지 않습니다.',
      steps: [
        _split(1),
        const AgentStep('음식 DB 검색', '없음'),
        if (isDone(ManagerTask.byName)) ...const [
          AgentStep('저장된 제품 검색', '방금 등록한 제품을 찾음'),
          AgentStep('결과 보내기', '등록된 값으로 바로 보냄'),
        ] else
          const AgentStep(
            '확인 대기 목록 검색',
            '같은 제품이 등록을 기다리는 중',
            kind: StepKind.person,
          ),
      ],
      foods: const [_chestnut],
      afterSending: '웹검색도, 매니저의 확인도 다시 하지 않았습니다.',
    ),
    Meal(
      id: 'egg',
      title: '아침은 삶은 계란 2개, 현미밥 한 공기 먹었어요',
      status: MealStatus.sent,
      steps: [
        _split(2),
        const AgentStep('음식 DB 검색', '2개 모두 있음'),
        const AgentStep('양 계산', '120 g과 210 g'),
        _autoSend,
      ],
      foods: const [
        Food('삶은 계란', '2개 120 g', 180),
        Food('현미밥', '1공기 210 g', 361.2),
      ],
    ),
    Meal(
      id: 'stew',
      title: '점심에 김치찌개랑 밥 반 공기',
      status: MealStatus.sent,
      steps: [
        _split(2),
        const AgentStep('음식 DB 검색', '2개 모두 있음'),
        const AgentStep('양 계산', '김치찌개는 양이 없어 1인분으로 봄'),
        _autoSend,
      ],
      foods: const [_stew, _halfBowl],
    ),
    Meal(
      id: 'tteokbokki',
      title: '떡볶이 1인분 + 참치김밥 한 줄',
      status: MealStatus.sent,
      steps: [
        _split(2),
        const AgentStep('음식 DB 검색', '2개 모두 있음'),
        const AgentStep('양 계산', '180 g과 250 g'),
        _autoSend,
      ],
      foods: const [
        Food('떡볶이', '1인분 180 g', 259.2),
        Food('참치김밥', '1줄 250 g', 435),
      ],
    ),
    Meal(
      id: 'bibimbap',
      title: '비빔밥',
      status: MealStatus.sent,
      steps: [
        _split(1),
        const AgentStep('음식 DB 검색', '있음'),
        const AgentStep('양 계산', '양이 없어 1인분으로 봄'),
        _autoSend,
      ],
      foods: const [Food('비빔밥', '1인분 450 g', 639)],
    ),
  ];
}
