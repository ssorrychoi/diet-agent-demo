import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'common.dart';

class TrustSection extends StatelessWidget {
  const TrustSection({super.key});

  static const _results = [
    (
      '영양정보 사진 34장 중 32장',
      '정답대로 읽거나, 표가 없으면 다시 찍어 달라고 했습니다. 처음 채점은 31장이었고, 사진만으로 정답을 정할 수 없는 값 하나를 채점에서 뺐습니다. 남은 2장은 틀린 값이 아니라 빈칸입니다.',
    ),
    ('식단 문장 25개 중 25개', '음식과 양을 맞게 나눴습니다. 열량이 실제 음식과 같은지는 재지 않았습니다.'),
    (
      '웹검색 13건 중 8건',
      '6건은 제품을 맞게 찾았고, 2건은 답이 없는 문제에 없다고 답했습니다. 신제품 2개를 묻는 4건은 찾지 못했습니다. 1건은 개인 블로그의 값을 가져와 포장지와 달랐습니다. 그래서 웹에서 찾은 값은 언제나 매니저가 확인합니다.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.ink, width: 3)),
    ),
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 18,
      children: [
        Heading(
          '얼마나 믿을 수 있나',
          style: AppText.section.copyWith(fontSize: 22),
          level: 2,
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final results = [
              for (final (title, text) in _results) _result(title, text),
            ];
            return constraints.maxWidth < 760
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 20,
                    children: results,
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 32,
                    children: [
                      for (final result in results) Expanded(child: result),
                    ],
                  );
          },
        ),
        const Prose(
          '사진과 문장은 2026년 12월 26일, 웹검색은 12월 28일에 Claude Opus 5.6으로 한 번씩 실행한 작은 시험입니다. '
          '음식 사진을 알아보는 기능은 아직 만들지 않았고, 음식 사진 식단은 예시입니다. '
          '10건은 시연용으로 고른 사례라 자동으로 끝난 비율이 실제 비율을 뜻하지 않습니다. '
          '새로고침하면 처음으로 돌아갑니다. '
          '음식 자료: 식약처 전국통합식품영양성분정보. '
          '영양정보 사진: Open Food Facts 기여자, CC BY-SA 3.0, 표 부분만 잘라 사용.',
          style: AppText.small,
        ),
        const Wrap(
          spacing: 20,
          children: [
            WebLink(
              '사진 원본',
              'https://world.openfoodfacts.org/product/8801043016025',
            ),
            WebLink(
              '사진 이용 조건',
              'https://creativecommons.org/licenses/by-sa/3.0/deed.ko',
            ),
          ],
        ),
      ],
    ),
  );

  Widget _result(String title, String text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Prose(title, style: AppText.section.copyWith(fontSize: 24)),
      Prose(text, style: AppText.body.copyWith(color: AppColors.body)),
    ],
  );
}
