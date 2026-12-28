import 'package:material_ui/material_ui.dart';

import 'demo_state.dart';
import 'meal.dart';
import 'theme.dart';
import 'tutorial_text.dart';
import 'widgets/common.dart';
import 'widgets/meal_detail.dart';
import 'widgets/task_actions.dart';

/// 식단 4건을 한 단계씩 따라 하는 화면.
///
/// 지금 단계까지만 보여주고, 파란 단추는 언제나 지금 단계에만 있다.
class TutorialView extends StatefulWidget {
  const TutorialView({super.key, required this.state});

  final DemoState state;

  @override
  State<TutorialView> createState() => _TutorialViewState();
}

class _TutorialViewState extends State<TutorialView> {
  final _scroll = ScrollController();
  final _currentKey = GlobalKey();

  DemoState get _state => widget.state;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _advance(VoidCallback change) {
    final before = _state.selected.id;
    change();
    if (_state.view != DemoView.tutorial) return;
    if (_state.selected.id != before) {
      _scroll.jumpTo(0);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _currentKey.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(target)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = TutorialStep.values.take(_state.step.index + 1);
    return Column(
      children: [
        _Progress(state: _state),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    for (final step in steps)
                      _StepCard(
                        key: step == _state.step
                            ? _currentKey
                            : ValueKey((_state.selected.id, step)),
                        state: _state,
                        step: step,
                        onAdvance: _advance,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 화면 위에 늘 붙어 있는 진행 표시.
class _Progress extends StatelessWidget {
  const _Progress({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) {
    final task = state.selected.task!;
    final total = ManagerTask.values.length;
    return Material(
      color: AppColors.ink,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 752),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '식단 $total건 중 ${task.index + 1}번째',
                        style: AppText.strong.copyWith(color: Colors.white),
                      ),
                    ),
                    TextButton(
                      onPressed: state.openInbox,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.onDarkMuted,
                        minimumSize: const Size(0, 44),
                      ),
                      child: const Text('설명 건너뛰기'),
                    ),
                  ],
                ),
                ExcludeSemantics(
                  child: Row(
                    spacing: 6,
                    children: [
                      for (final each in ManagerTask.values)
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              color: const Color(0xFF7FA6FF),
                              backgroundColor: const Color(0xFF56606E),
                              value: each.index < task.index
                                  ? 1
                                  : each == task
                                  ? (state.step.index + 1) /
                                        TutorialStep.values.length
                                  : 0,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    super.key,
    required this.state,
    required this.step,
    required this.onAdvance,
  });

  final DemoState state;
  final TutorialStep step;
  final void Function(VoidCallback) onAdvance;

  static const _who = {
    TutorialStep.submitted: '회원',
    TutorialStep.agent: 'AI 에이전트',
    TutorialStep.action: '매니저 (내가 할 일)',
    TutorialStep.result: '결과',
  };

  String get _nextLabel => switch (step) {
    TutorialStep.submitted => '다음: 에이전트가 한 일 보기',
    TutorialStep.agent => '다음: 내가 할 일 보기',
    _ => switch (state.nextTask) {
      null => '마무리 보기',
      final next => '다음: ${next.index + 1}번째 식단 보기',
    },
  };

  @override
  Widget build(BuildContext context) {
    final current = step == state.step;
    final (:title, :text) = tutorialText(state, step);
    return Panel(
      borderColor: current ? AppColors.blue : AppColors.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Text(
                _who[step]!,
                style: AppText.label.copyWith(
                  color: current ? AppColors.blue : AppColors.muted,
                ),
              ),
              Semantics(
                liveRegion: current,
                child: Heading(
                  title,
                  style: AppText.section.copyWith(fontSize: 22),
                  level: 2,
                ),
              ),
              Prose(text, style: AppText.lead),
            ],
          ),
          ?_content(current),
          if (current && step != TutorialStep.action)
            PrimaryButton(
              _nextLabel,
              onPressed: () => onAdvance(state.nextStep),
              hint: _isFirst ? '다 읽었으면 여기를 눌러 주세요' : null,
            ),
        ],
      ),
    );
  }

  bool get _isFirst =>
      state.selected.task == ManagerTask.byName &&
      step == TutorialStep.submitted;

  Widget? _content(bool current) {
    final meal = state.selected;
    return switch (step) {
      TutorialStep.submitted => SubmittedMeal(meal),
      // 넘긴 뒤의 단계는 아래 카드에서 이어지므로 여기서는 뺀다.
      TutorialStep.agent => AgentSteps(
        meal,
        steps: meal.steps.sublist(0, meal.steps.length - 1),
      ),
      TutorialStep.action =>
        current
            ? TaskActions(state: state, onFinish: onAdvance, guided: true)
            : null,
      TutorialStep.result =>
        meal.status == MealStatus.waiting
            ? WaitingNote(meal.waitingFor)
            : SentResult(meal, showNote: false),
    };
  }
}
