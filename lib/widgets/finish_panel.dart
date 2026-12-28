import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../theme.dart';
import 'common.dart';

class FinishPanel extends StatelessWidget {
  const FinishPanel({super.key, required this.onRestart});

  final VoidCallback onRestart;

  static const _learned = [
    '이름만 있으면 영양정보를, 영양정보만 있으면 이름을 웹에서 찾습니다.',
    '찾은 제품은 한 번만 확인하면 다음 회원부터 저절로 계산됩니다.',
    '사진으로 어림한 양은 사람이 고칩니다.',
    '찾지 못한 값은 지어내지 않고 모른다고 답합니다.',
  ];

  static const _links = {'기획서': planUrl, '코드': codeUrl};

  @override
  Widget build(BuildContext context) {
    final learned = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        const Heading('방금 본 것', style: AppText.section, level: 2),
        for (final line in _learned) Prose(line),
        const Prose('아래는 매니저가 보는 업무함입니다. 다른 식단도 눌러 에이전트가 한 일을 볼 수 있습니다.'),
      ],
    );
    final more = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        const Heading('더 보기', style: AppText.section, level: 2),
        for (final MapEntry(key: name, value: url) in _links.entries)
          if (url != null)
            WebLink(name, url)
          else
            Text('$name (준비 중)', style: AppText.body),
        const Heading('만든 사람', style: AppText.section, level: 2),
        const Text(authorName, style: AppText.strong),
        const WebLink(authorEmail, 'mailto:$authorEmail'),
        OutlinedButton(onPressed: onRestart, child: const Text('처음부터 다시 하기')),
      ],
    );
    return Panel(
      borderColor: AppColors.blue,
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 600
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [learned, more],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 40,
                children: [
                  Expanded(flex: 2, child: learned),
                  Expanded(child: more),
                ],
              ),
      ),
    );
  }
}
