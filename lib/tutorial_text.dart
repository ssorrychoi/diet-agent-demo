import 'demo_state.dart';
import 'meal.dart';

typedef StepText = ({String title, String text});

/// 튜토리얼의 단계 설명. 처음 보는 사람이 이것만 읽고 따라 할 수 있어야 한다.
StepText tutorialText(DemoState state, TutorialStep step) {
  final meal = state.selected;
  final kcal = formatNumber(meal.totalKcal);
  return switch ((meal.task!, step)) {
    (ManagerTask.byName, TutorialStep.submitted) => (
      title: '회원이 점심에 먹은 것을 올렸어요',
      text: '음식은 김치찌개, 밥, 맛군밤 세 가지예요. 세 가지의 칼로리를 더해서 보내 줘야 해요.',
    ),
    (ManagerTask.byName, TutorialStep.agent) => (
      title: '에이전트가 먼저 음식을 찾았어요',
      text:
          '김치찌개와 밥은 음식 DB(음식별 영양정보를 모아 둔 곳)에 있었어요. '
          '맛군밤은 DB에 없어서, 에이전트가 이름으로 웹을 검색해 영양정보를 찾아왔어요. '
          '파란 상자는 AI를 실제로 실행한 기록이에요.',
    ),
    (ManagerTask.byName, TutorialStep.action) => (
      title: '웹에서 찾은 값을 확인해 주세요',
      text:
          '처음 보는 제품은 매니저가 한 번 확인해요. 회원은 "CJ 맛군밤 한 봉지"를 먹었다고 했어요. '
          '아래 제품과 같으면 파란 버튼을 누르세요.',
    ),
    (ManagerTask.byName, TutorialStep.result) => (
      title: '회원에게 $kcal kcal를 보냈어요',
      text:
          '확인한 맛군밤은 DB에 저장됐어요. 같은 맛군밤을 먹고 기다리던 다른 회원에게도 결과가 저절로 갔어요. '
          '새 제품은 한 번만 확인하면 돼요.',
    ),
    (ManagerTask.byValues, TutorialStep.submitted) => (
      title: '이번에는 사진만 올렸어요',
      text: '영양정보 표만 찍혀 있고 음식 이름이 없어요. 무엇을 먹었는지부터 알아내야 해요.',
    ),
    (ManagerTask.byValues, TutorialStep.agent) => (
      title: '에이전트가 숫자로 음식을 찾았어요',
      text:
          '사진에 적힌 값으로 웹을 검색했더니 농심 육개장 큰사발이 후보로 나왔어요. '
          '그 이름으로 다시 검색해서 값이 같은 페이지를 찾았어요.',
    ),
    (ManagerTask.byValues, TutorialStep.action) => (
      title: '두 값이 같은지 비교해 주세요',
      text:
          '가운데는 회원의 사진, 오른쪽은 찾은 제품의 값이에요. 다른 쇼핑몰에는 값이 다르게 적혀 있어서 '
          '사람이 한 번 더 봐요. 모두 같으면 파란 버튼을 누르세요. '
          '확실하지 않을 때는 회원에게 이름을 물어볼 수도 있어요.',
    ),
    (ManagerTask.byValues, TutorialStep.result) =>
      state.askedName
          ? (
              title: '회원에게 음식 이름을 물었어요',
              text: '답이 오면 에이전트가 이어서 처리해요. 매니저가 지금 할 일은 끝났어요.',
            )
          : (
              title: '회원에게 $kcal kcal를 보냈어요',
              text: '이름이 없는 사진이었지만, 영양정보만으로 무엇을 먹었는지 찾아냈어요.',
            ),
    (ManagerTask.amount, TutorialStep.submitted) => (
      title: '이번에는 음식 사진이에요',
      text:
          '밥, 배추김치, 붉은 국물 음식이 보여요. 얼마나 먹었는지는 적혀 있지 않아요. '
          '음식 사진을 알아보는 기능은 아직 만들지 않아서, 이 식단은 흐름을 보여주는 예시예요.',
    ),
    (ManagerTask.amount, TutorialStep.agent) => (
      title: '에이전트가 음식과 양을 어림해요',
      text:
          '기능을 만들면 이렇게 움직여요. 이름이 확실하지 않은 음식은 추측하지 않고 회원에게 물어요. '
          '먹은 양은 사진을 보고 어림해요.',
    ),
    (ManagerTask.amount, TutorialStep.action) => (
      title: '먹은 양을 고쳐 보세요',
      text:
          '사진으로 어림한 양은 틀릴 수 있어서 매니저가 확인해요. '
          '연습으로 밥의 "절반"을 눌러 보세요. 아래 합계가 바로 바뀌어요. 그다음 파란 버튼을 누르세요.',
    ),
    (ManagerTask.amount, TutorialStep.result) => (
      title: '회원에게 $kcal kcal를 보냈어요',
      text: '어림은 에이전트가 하고, 마지막 양은 매니저가 정했어요.',
    ),
    (ManagerTask.notFound, TutorialStep.submitted) => (
      title: '마지막은 새로 나온 과자예요',
      text: '회원이 농심 포테토칩 매콤까르보맛을 한 봉지 먹었다고 적었어요.',
    ),
    (ManagerTask.notFound, TutorialStep.agent) => (
      title: '이번에는 에이전트도 찾지 못했어요',
      text:
          '검색어를 바꿔 가며 다섯 번 찾았고 농심몰에서 제품도 찾았지만, 칼로리는 확인할 수 없었어요. '
          '에이전트는 모르는 칼로리를 지어내지 않고 매니저에게 넘겼어요.',
    ),
    (ManagerTask.notFound, TutorialStep.action) => (
      title: '모르면 모른다고 답해 주세요',
      text: '확실한 값이 없으면 짐작해서 보내지 않아요. 파란 버튼을 눌러 회원에게 알려 주세요.',
    ),
    (ManagerTask.notFound, TutorialStep.result) =>
      meal.answeredUnknown
          ? (
              title: '회원에게 찾지 못했다고 답했어요',
              text: '틀린 칼로리를 보내는 것보다 나아요. 이제 식단 4건을 모두 처리했어요.',
            )
          : (
              title: '회원에게 $kcal kcal를 보냈어요',
              text: '직접 찾은 값을 저장해서 다음 회원부터는 바로 계산해요. 이제 식단 4건을 모두 처리했어요.',
            ),
  };
}
