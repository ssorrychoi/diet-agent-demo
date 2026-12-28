import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../demo_state.dart';
import '../meal.dart';
import '../theme.dart';
import 'common.dart';

/// 고른 식단에서 매니저가 할 일.
class TaskActions extends StatelessWidget {
  const TaskActions({
    super.key,
    required this.state,
    required this.onFinish,
    this.guided = false,
  });

  final DemoState state;
  final void Function(VoidCallback) onFinish;

  /// 튜토리얼에서는 제목을 단계 설명이 대신하고, 누를 곳을 말로 알려 준다.
  final bool guided;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (!guided) Heading(_title(state.selected.task!)),
      _action(guided ? '표를 확인했으면 여기를 눌러 주세요' : null),
    ],
  );

  static String _title(ManagerTask task) => switch (task) {
    ManagerTask.byName => '같은 제품의 값인지 보고 등록해 주세요',
    ManagerTask.byValues => '찾은 제품이 맞는지 봐 주세요',
    ManagerTask.amount => '사진으로 어림한 양이 맞는지 봐 주세요',
    ManagerTask.notFound => '찾지 못한 값을 어떻게 할지 정해 주세요',
  };

  Widget _action(String? hint) => switch (state.selected.task!) {
    ManagerTask.byName => _ByName(() => onFinish(state.registerByName), hint),
    ManagerTask.byValues => _ByValues(
      onRegister: () => onFinish(state.registerByValues),
      onAsk: () => onFinish(state.askMemberForName),
      hint: hint,
    ),
    ManagerTask.amount => _Amount(
      state,
      () => onFinish(state.confirmAmount),
      guided ? '양을 정했으면 여기를 눌러 주세요' : null,
    ),
    ManagerTask.notFound => _NotFound(
      state,
      onFinish,
      guided ? '여기를 눌러 답해 주세요' : null,
    ),
  };
}

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 14,
  children: children,
);

class _ByName extends StatelessWidget {
  const _ByName(this.onRegister, this.hint);

  final VoidCallback onRegister;
  final String? hint;

  @override
  Widget build(BuildContext context) => _column([
    Text.rich(
      TextSpan(
        children: [
          proseSpan('회원이 적은 이름으로 찾은 제품은 '),
          proseSpan('CJ 맛군밤 60 g', style: AppText.strong),
          proseSpan('입니다. 온라인 판매 페이지에 적힌 값입니다.'),
        ],
      ),
      style: AppText.body,
    ),
    const ValueTable(
      header: ['영양정보', '1봉지 60 g'],
      rows: [
        ['열량', '115 kcal'],
        ['탄수화물', '24 g'],
        ['당류', '5 g'],
        ['단백질', '3 g'],
        ['지방', '0.9 g'],
        ['나트륨', '5 mg'],
      ],
    ),
    const WebLink(
      '찾은 페이지 열기',
      'https://www.costco.co.kr/Foods/Snack/Nuts/CJ-Roasted-Chestnuts-60g-x-24pack/p/670137',
    ),
    PrimaryButton('등록하고 결과 보내기', onPressed: onRegister, hint: hint),
  ]);
}

class _ByValues extends StatelessWidget {
  const _ByValues({required this.onRegister, required this.onAsk, this.hint});

  final VoidCallback onRegister;
  final VoidCallback onAsk;
  final String? hint;

  @override
  Widget build(BuildContext context) => _column([
    Text.rich(
      TextSpan(
        children: [
          proseSpan('사진의 값으로 찾은 제품은 '),
          proseSpan('농심 육개장 큰사발', style: AppText.strong),
          proseSpan('입니다.'),
        ],
      ),
      style: AppText.body,
    ),
    const ValueTable(
      header: ['영양정보', '회원의 사진', '찾은 제품'],
      rows: [
        ['총 내용량', '110 g', '110 g'],
        ['열량', '490 kcal', '490 kcal'],
        ['탄수화물', '73 g', '73 g'],
        ['단백질', '9 g', '9 g'],
        ['지방', '18 g', '18 g'],
        ['나트륨', '1,610 mg', '1,610 mg'],
      ],
    ),
    const Prose(
      'SSG 페이지에는 같은 제품이 470 kcal, 지방 16 g으로 적혀 있습니다. 표시값이 다른 버전일 수 있어 사람이 확인합니다.',
      style: AppText.small,
    ),
    const WebLink(
      '찾은 페이지 열기',
      'https://www.costco.co.kr/Foods/Processed-Food/PastaNoodles/Nongshim-Yukgaejang-Big-Bowl-Ramyeon-110g-x-16/p/675726',
    ),
    PrimaryButton('이 제품으로 등록하고 보내기', onPressed: onRegister, hint: hint),
    OutlinedButton(onPressed: onAsk, child: const Text('회원에게 이름 묻기')),
  ]);
}

class _Amount extends StatelessWidget {
  const _Amount(this.state, this.onConfirm, this.hint);

  final DemoState state;
  final VoidCallback onConfirm;
  final String? hint;

  @override
  Widget build(BuildContext context) => _column([
    _HalfOrAll('밥 1공기 210 g', state.halfRice, state.setHalfRice),
    _HalfOrAll('김치찌개 1인분 400 g', state.halfStew, state.setHalfStew),
    TotalRow(formatNumber(state.selected.totalKcal)),
    PrimaryButton('확인하고 결과 보내기', onPressed: onConfirm, hint: hint),
  ]);
}

class _HalfOrAll extends StatelessWidget {
  const _HalfOrAll(this.name, this.half, this.onChanged);

  final String name;
  final bool half;
  final ValueChanged<bool> onChanged;

  Widget _choice(String text, bool value) {
    final on = half == value;
    return Semantics(
      label: '$name, $text',
      button: true,
      selected: on,
      onTap: () => onChanged(value),
      excludeSemantics: true,
      child: OutlinedButton(
        onPressed: () => onChanged(value),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(70, 44),
          backgroundColor: on ? AppColors.selected : Colors.white,
          side: BorderSide(
            width: 2,
            color: on ? AppColors.blue : AppColors.line,
          ),
        ),
        child: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.only(bottom: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.line)),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        Text(name, style: AppText.strong),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [_choice('절반', true), _choice('전부', false)],
        ),
      ],
    ),
  );
}

class _NotFound extends StatefulWidget {
  const _NotFound(this.state, this.onFinish, this.hint);

  final DemoState state;
  final void Function(VoidCallback) onFinish;
  final String? hint;

  @override
  State<_NotFound> createState() => _NotFoundState();
}

class _NotFoundState extends State<_NotFound> {
  static const _labels = ['열량 kcal', '탄수화물 g', '단백질 g', '지방 g'];
  late final List<TextEditingController> _fields;
  late bool _writing = widget.state.entry.kcal != null;

  @override
  void initState() {
    super.initState();
    // 다른 식단을 보고 돌아와도 적던 값이 남아 있게 한다.
    final entry = widget.state.entry;
    _fields = [
      for (final value in [
        entry.kcal,
        entry.carbohydrate,
        entry.protein,
        entry.fat,
      ])
        TextEditingController(text: value == null ? '' : '$value'),
    ];
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  void _save() {
    final [kcal, carbohydrate, protein, fat] = [
      for (final field in _fields) double.tryParse(field.text),
    ];
    widget.state.setEntry(
      ManualEntry(
        kcal: kcal,
        carbohydrate: carbohydrate,
        protein: protein,
        fat: fat,
      ),
    );
  }

  String _check() {
    final entry = widget.state.entry;
    if (!entry.isComplete) return '네 값을 적으면 열량을 검산합니다.';
    final calculated = formatNumber(entry.calculatedKcal!);
    return caloriesMatch(entry.kcal!, entry.calculatedKcal!)
        ? '열량 검산 통과. 계산한 열량은 $calculated kcal입니다.'
        : '계산한 열량은 $calculated kcal로 차이가 큽니다. 다시 확인해 주세요.';
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return _column([
      const Prose('농심몰의 제품 페이지는 찾았지만, 칼로리는 확인하지 못했습니다.'),
      PrimaryButton(
        '찾지 못했다고 보내기',
        onPressed: () => widget.onFinish(state.answerUnknown),
        hint: widget.hint,
      ),
      if (!_writing)
        OutlinedButton(
          onPressed: () => setState(() => _writing = true),
          child: const Text('직접 찾은 값을 적기'),
        )
      else ...[
        const WebLink(
          '네이버에서 검색',
          'https://search.naver.com/search.naver?query=%EB%86%8D%EC%8B%AC+%ED%8F%AC%ED%85%8C%ED%86%A0%EC%B9%A9+%EB%A7%A4%EC%BD%A4%EA%B9%8C%EB%A5%B4%EB%B3%B4%EB%A7%9B+%EC%98%81%EC%96%91%EC%A0%95%EB%B3%B4',
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, label) in _labels.indexed)
              SizedBox(
                width: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    ExcludeSemantics(child: Text(label, style: AppText.small)),
                    Semantics(
                      label: label,
                      child: TextField(
                        controller: _fields[index],
                        onChanged: (_) => _save(),
                        style: AppText.body,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d{0,4}(\.\d?)?'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Prose(
            _check(),
            style: AppText.body.copyWith(color: AppColors.body),
          ),
        ),
        OutlinedButton(
          onPressed: state.entry.isComplete
              ? () => widget.onFinish(state.registerEntry)
              : null,
          child: const Text('적은 값으로 등록하고 보내기'),
        ),
      ],
    ]);
  }
}
