import 'package:material_ui/material_ui.dart';

import '../demo_state.dart';
import '../meal.dart';
import '../theme.dart';
import 'common.dart';
import 'meal_picture.dart';
import 'task_actions.dart';

class MealDetail extends StatelessWidget {
  const MealDetail({super.key, required this.state, required this.onFinish});

  final DemoState state;
  final void Function(VoidCallback) onFinish;

  @override
  Widget build(BuildContext context) {
    final meal = state.selected;
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [SubmittedMeal(meal), AgentSteps(meal)],
    );
    final right = switch (meal.status) {
      MealStatus.todo => TaskActions(state: state, onFinish: onFinish),
      MealStatus.waiting => WaitingNote(meal.waitingFor),
      MealStatus.sent => SentResult(meal),
    };
    return Panel(
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 560
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [left, right],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 28,
                children: [
                  Expanded(flex: 2, child: left),
                  Expanded(flex: 3, child: right),
                ],
              ),
      ),
    );
  }
}

class SubmittedMeal extends StatelessWidget {
  const SubmittedMeal(this.meal, {super.key});

  final Meal meal;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Text(meal.isExample ? '회원이 올린 것 (예시)' : '회원이 올린 것', style: AppText.label),
      switch (meal.submission) {
        Submission.text => Prose(
          meal.title,
          style: AppText.section.copyWith(fontSize: 19),
        ),
        Submission.labelPhoto => ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.asset(
            'assets/images/nutrition_label.jpg',
            semanticLabel: '제품 이름 없이 영양정보 표만 보이는 사진. 총 내용량 110 g, 490 kcal',
          ),
        ),
        Submission.foodPhoto => const MealPicture(),
      },
    ],
  );
}

/// 에이전트가 거친 단계. 실제로 실행한 기록은 상자로 묶어 예시와 구분한다.
class AgentSteps extends StatelessWidget {
  const AgentSteps(this.meal, {super.key, this.steps});

  final Meal meal;

  /// 일부 단계만 보여줄 때 쓴다.
  final List<AgentStep>? steps;

  @override
  Widget build(BuildContext context) {
    final steps = this.steps ?? meal.steps;
    final recorded = steps.where((step) => step.recorded).toList();
    final before = steps.takeWhile((step) => !step.recorded);
    final after = steps.skip(before.length + recorded.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        const Text('에이전트가 한 일', style: AppText.label),
        for (final step in before) _StepRow(step),
        if (recorded.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.selected,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '실제 실행 기록',
                      style: AppText.label.copyWith(color: AppColors.blue),
                    ),
                    Prose(meal.runInfo, style: AppText.small),
                  ],
                ),
                for (final step in recorded) _StepRow(step),
              ],
            ),
          ),
        for (final step in after) _StepRow(step),
        Prose(
          meal.isExample
              ? '예시입니다. 음식 사진을 알아보는 기능은 아직 만들지 않았습니다.'
              : recorded.isEmpty
              ? '흐름을 보여주는 예시이고, AI를 실행한 기록은 아닙니다.'
              : '상자 밖의 단계는 흐름을 보여주는 예시입니다.',
          style: AppText.small,
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow(this.step);

  final AgentStep step;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.only(top: 7),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: switch (step.kind) {
            StepKind.agent => AppColors.blue,
            StepKind.decision => AppColors.ink,
            StepKind.person => AppColors.person,
          },
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(step.tool, style: AppText.strong),
            Prose(step.result, style: AppText.body.copyWith(height: 1.45)),
            if (step.reason case final reason?)
              Prose(reason, style: AppText.small),
            for (final detail in step.details)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Prose('검색어: $detail', style: AppText.small),
              ),
          ],
        ),
      ),
    ],
  );
}

class WaitingNote extends StatelessWidget {
  const WaitingNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: AppColors.waiting,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Prose(text, style: AppText.body.copyWith(color: AppColors.person)),
  );
}

class SentResult extends StatelessWidget {
  const SentResult(this.meal, {super.key, this.showNote = true});

  final Meal meal;

  /// 보낸 뒤에 일어난 일. 튜토리얼에서는 단계 설명이 대신한다.
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    if (meal.answeredUnknown) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Heading('회원에게 보낸 답'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.ground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Prose(
              '${meal.foods.single.name}의 영양정보를 확인하지 못해 칼로리를 계산하지 못했어요.',
              style: AppText.body,
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const Heading('회원에게 보낸 결과'),
        for (final food in meal.foods)
          Container(
            padding: const EdgeInsets.only(bottom: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: '${food.name} ',
                      style: AppText.body,
                      children: [
                        TextSpan(text: food.amount, style: AppText.small),
                      ],
                    ),
                  ),
                ),
                Text('${formatNumber(food.kcal)} kcal', style: AppText.strong),
              ],
            ),
          ),
        TotalRow(formatNumber(meal.totalKcal)),
        if (showNote && meal.afterSending.isNotEmpty)
          Prose(
            meal.afterSending,
            style: AppText.body.copyWith(color: AppColors.body),
          ),
      ],
    );
  }
}
