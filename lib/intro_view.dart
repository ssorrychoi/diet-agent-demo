import 'package:material_ui/material_ui.dart';

import 'demo_state.dart';
import 'theme.dart';
import 'widgets/common.dart';

/// 처음 온 사람에게 무엇을 하는 곳인지 알려 주는 첫 화면.
class IntroView extends StatelessWidget {
  const IntroView({super.key, required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            const Heading(
              '식단 관리 서비스의 매니저가 되어 보세요',
              style: AppText.title,
              level: 1,
            ),
            const Prose(
              '회원이 먹은 것을 올리면 칼로리를 계산해 보내 주는 일이에요. '
              '스프린트에서는 매니저가 이 일을 모두 손으로 했어요. 이제 AI 에이전트가 먼저 하고, 매니저는 마지막에 확인만 해요.',
              style: AppText.lead,
            ),
            const Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: [
                  Heading('식단 한 건은 이렇게 처리돼요', level: 2),
                  _Stage(1, '회원', '먹은 것을 글이나 사진으로 올려요.'),
                  _Stage(2, 'AI 에이전트', '음식과 양을 찾아 칼로리를 계산해요.'),
                  _Stage(3, '매니저', '맞는지 확인하고 회원에게 보내요.', isYou: true),
                ],
              ),
            ),
            PrimaryButton(
              '따라 하며 시작하기',
              onPressed: state.startTutorial,
              hint: '식단 4건을 하나씩 같이 해 봐요',
            ),
            TextButton(
              onPressed: state.openInbox,
              child: const Text('설명 없이 업무함 보기', style: AppText.body),
            ),
            const Prose(
              '저장한 결과로 움직이는 데모예요. 무엇을 눌러도 실제로 전송되거나 저장되지 않아요.',
              style: AppText.small,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Stage extends StatelessWidget {
  const _Stage(this.number, this.who, this.what, {this.isYou = false});

  final int number;
  final String who;
  final String what;
  final bool isYou;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 14,
    children: [
      CircleAvatar(
        radius: 18,
        backgroundColor: isYou ? AppColors.blue : AppColors.ground,
        foregroundColor: isYou ? Colors.white : AppColors.ink,
        child: Text('$number', style: AppText.strong),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isYou ? '$who (내가 할 일)' : who,
              style: AppText.strong.copyWith(
                color: isYou ? AppColors.blue : AppColors.ink,
              ),
            ),
            Prose(what),
          ],
        ),
      ),
    ],
  );
}
