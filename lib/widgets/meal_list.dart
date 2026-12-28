import 'package:material_ui/material_ui.dart';

import '../demo_state.dart';
import '../meal.dart';
import '../theme.dart';
import 'common.dart';

class MealList extends StatelessWidget {
  const MealList({super.key, required this.state, required this.onSelect});

  final DemoState state;
  final ValueChanged<String> onSelect;

  static const _groups = {
    MealStatus.todo: '내가 확인할 것',
    MealStatus.waiting: '기다리는 중',
    MealStatus.sent: '결과를 보냄',
  };

  @override
  Widget build(BuildContext context) => Panel(
    borderColor: AppColors.ink,
    padding: EdgeInsets.zero,
    child: Material(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.ink, width: 2),
              ),
            ),
            child: Heading(
              '올라온 식단 ${state.meals.length}건',
              style: AppText.section.copyWith(fontSize: 18),
              level: 2,
            ),
          ),
          for (final MapEntry(key: status, value: name) in _groups.entries)
            ..._group(name, state.withStatus(status)),
        ],
      ),
    ),
  );

  List<Widget> _group(String name, List<Meal> meals) => [
    if (meals.isNotEmpty)
      Container(
        color: const Color(0xFFF6F8FA),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Text('$name ${meals.length}건', style: AppText.label),
      ),
    for (final meal in meals)
      _MealTile(
        meal: meal,
        selected: meal.id == state.selected.id,
        onTap: () => onSelect(meal.id),
      ),
  ];
}

class _MealTile extends StatelessWidget {
  const _MealTile({
    required this.meal,
    required this.selected,
    required this.onTap,
  });

  final Meal meal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sent = meal.status == MealStatus.sent;
    final note = !sent
        ? meal.note
        : meal.answeredUnknown
        ? '찾지 못했다고 답함'
        : '${formatNumber(meal.totalKcal)} kcal';
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.selected : null,
            border: const Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Prose(meal.title, style: AppText.strong),
              Text(
                note,
                style: AppText.small.copyWith(
                  color: sent ? AppColors.muted : AppColors.person,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
