import 'package:material_ui/material_ui.dart';

import 'demo_state.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/finish_panel.dart';
import 'widgets/guide_bar.dart';
import 'widgets/meal_detail.dart';
import 'widgets/meal_list.dart';
import 'widgets/trust_section.dart';

const _narrowWidth = 760.0;

/// 매니저가 보는 업무함 전체. 설명 없이 자유롭게 눌러 본다.
class InboxView extends StatefulWidget {
  const InboxView({super.key, required this.state});

  final DemoState state;

  @override
  State<InboxView> createState() => _InboxViewState();
}

class _InboxViewState extends State<InboxView> {
  DemoState get _state => widget.state;
  final _guideKey = GlobalKey();
  final _finishKey = GlobalKey();
  final _detailKey = GlobalKey();

  bool get _isNarrow => MediaQuery.sizeOf(context).width < _narrowWidth;

  void _open(VoidCallback change) {
    change();
    if (_isNarrow) _scrollTo(_detailKey);
  }

  /// 일을 끝내면 안내로 올라가 "다음 할 일" 단추가 보이게 한다.
  void _finish(VoidCallback change) {
    change();
    _scrollTo(_state.isFinished ? _finishKey : _guideKey);
  }

  void _scrollTo(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key.currentContext;
      if (target == null || !target.mounted) return;
      final still = MediaQuery.disableAnimationsOf(target);
      Scrollable.ensureVisible(
        target,
        duration: still ? Duration.zero : const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignmentPolicy: key == _detailKey
            ? ScrollPositionAlignmentPolicy.explicit
            : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1240),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _isNarrow ? 16 : 32,
            vertical: _isNarrow ? 24 : 36,
          ),
          child: _content(),
        ),
      ),
    ),
  );

  Widget _content() {
    final list = MealList(
      state: _state,
      onSelect: (id) => _open(() => _state.select(id)),
    );
    final detail = MealDetail(
      key: _detailKey,
      state: _state,
      onFinish: _finish,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        if (_state.isFinished) ...[
          Heading(
            key: _finishKey,
            '수고하셨어요. 식단 4건을 모두 처리했어요',
            style: AppText.title,
            level: 1,
          ),
          FinishPanel(onRestart: _state.startTutorial),
        ] else
          _Header(onTutorial: _state.startTutorial),
        GuideBar(
          key: _guideKey,
          state: _state,
          onOpenTask: (task) => _open(() => _state.openTask(task)),
        ),
        if (_isNarrow) ...[
          detail,
          list,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              SizedBox(width: 320, child: list),
              Expanded(child: detail),
            ],
          ),
        const SizedBox(height: 8),
        const TrustSection(),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onTutorial});

  final VoidCallback onTutorial;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 1000),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Semantics(
          headingLevel: 1,
          child: const Prose(
            '매니저가 모두 하던 식단 분석, 이제 에이전트가 먼저 합니다',
            style: AppText.title,
          ),
        ),
        Prose(
          '스프린트의 매니저는 올라온 식단마다 음식을 검색하고, 없으면 웹에서 찾아 등록한 뒤 칼로리를 보냈습니다. '
          '이제 매니저에게는 에이전트가 끝내지 못한 일만 남습니다. 매니저가 되어 남은 4건을 처리해 보세요.',
          style: AppText.body.copyWith(color: AppColors.body),
        ),
        const Prose(
          '저장한 결과로 움직이는 데모입니다. 무엇을 눌러도 실제로 전송되거나 저장되지 않습니다.',
          style: AppText.small,
        ),
        OutlinedButton(
          onPressed: onTutorial,
          child: const Text('설명을 보며 처음부터 하기'),
        ),
      ],
    ),
  );
}
