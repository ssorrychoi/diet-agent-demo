import 'package:material_ui/material_ui.dart';

import '../demo_state.dart';
import '../meal.dart';
import '../theme.dart';
import 'common.dart';

/// 지금 할 일과 다음에 누를 것을 알려 주는 띠.
class GuideBar extends StatelessWidget {
  const GuideBar({super.key, required this.state, required this.onOpenTask});

  final DemoState state;
  final ValueChanged<ManagerTask> onOpenTask;

  static String _instruction(ManagerTask task) => switch (task) {
    ManagerTask.byName =>
      '회원이 적은 이름으로 찾은 영양정보입니다. 같은 제품인지 보고 "등록하고 결과 보내기"를 누르세요.',
    ManagerTask.byValues =>
      '사진에 이름이 없어 영양정보의 값으로 음식을 찾았습니다. 두 값이 같은지 비교하고 보내세요.',
    ManagerTask.amount => '사진을 보고 밥이나 찌개의 양을 고친 뒤 "확인하고 결과 보내기"를 누르세요.',
    ManagerTask.notFound =>
      '에이전트가 웹에서도 영양정보를 찾지 못했습니다. "찾지 못했다고 보내기"를 누르거나 직접 찾은 값을 적으세요.',
  };

  String _outcome(Meal meal) => switch (meal.task!) {
    ManagerTask.byName => '기다리던 다른 회원의 맛군밤 식단도 함께 끝났습니다. 새 제품은 한 번만 확인하면 됩니다.',
    ManagerTask.byValues =>
      state.askedName
          ? '확실하지 않으면 회원에게 이름을 묻습니다.'
          : '이름을 몰라도 영양정보만으로 식단을 기록했습니다.',
    ManagerTask.amount => '고친 양으로 계산한 칼로리가 회원에게 갔습니다.',
    ManagerTask.notFound =>
      meal.answeredUnknown
          ? '모르는 값은 저장하지 않아 다음 계산에도 쓰지 않습니다.'
          : '적어 주신 값을 저장해 다음 회원부터 바로 계산합니다.',
  };

  (String, String) _message() {
    final meal = state.selected;
    final task = meal.task;
    if (task == null) {
      return (
        state.isFinished ? '4건을 모두 처리했습니다' : '둘러보는 중입니다',
        meal.status == MealStatus.waiting
            ? '에이전트가 답을 기다리는 식단이라 매니저가 할 일이 없습니다.'
            : '매니저 없이 끝난 식단입니다. 아래에서 에이전트가 한 일을 볼 수 있습니다.',
      );
    }
    if (!state.isDone(task)) {
      return ('할 일 ${task.index + 1}. ${task.label}', _instruction(task));
    }
    return (state.isFinished ? '4건을 모두 처리했습니다' : '잘 보냈습니다', _outcome(meal));
  }

  @override
  Widget build(BuildContext context) {
    final (title, text) = _message();
    final current = state.selected.task;
    final next = state.nextTask;
    final showNext = next != null && (current == null || state.isDone(current));
    final message = Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(title, style: AppText.section.copyWith(fontSize: 18)),
          Prose(
            text,
            style: AppText.body.copyWith(color: AppColors.onDarkMuted),
          ),
        ],
      ),
    );
    final button = showNext
        ? FilledButton(
            onPressed: () => onOpenTask(next),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.ink,
            ),
            child: Text('다음 할 일: ${next.label}'),
          )
        : null;
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(10),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 600;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  if (narrow) ...[
                    message,
                    ?button,
                  ] else
                    Row(
                      spacing: 28,
                      children: [
                        Expanded(child: message),
                        ?button,
                      ],
                    ),
                  _TaskSteps(state: state, narrow: narrow, onOpen: onOpenTask),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TaskSteps extends StatelessWidget {
  const _TaskSteps({
    required this.state,
    required this.narrow,
    required this.onOpen,
  });

  final DemoState state;
  final bool narrow;
  final ValueChanged<ManagerTask> onOpen;

  Widget _step(ManagerTask task) {
    final done = state.isDone(task);
    final current = state.selected.task == task;
    return Semantics(
      selected: current,
      child: InkWell(
        onTap: () => onOpen(task),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                width: 4,
                color: current
                    ? Colors.white
                    : done
                    ? const Color(0xFF7FA6FF)
                    : const Color(0xFF56606E),
              ),
            ),
          ),
          child: Text.rich(
            TextSpan(
              text: '${task.index + 1}. ${task.label}',
              style: AppText.strong,
              children: [
                if (done)
                  TextSpan(
                    text: '  끝남',
                    style: AppText.small.copyWith(color: AppColors.onDarkMuted),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      for (final task in ManagerTask.values) Expanded(child: _step(task)),
    ];
    if (!narrow) return Row(spacing: 8, children: steps);
    return Column(
      spacing: 4,
      children: [
        Row(spacing: 8, children: steps.sublist(0, 2)),
        Row(spacing: 8, children: steps.sublist(2)),
      ],
    );
  }
}
