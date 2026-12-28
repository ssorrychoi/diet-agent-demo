import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../theme.dart';

/// 한글 낱말이 줄 끝에서 쪼개지지 않게 글자 사이를 붙인다.
///
/// Flutter에는 CSS의 `word-break: keep-all`이 없어 폭 없는 문자(U+2060)를 넣는다.
String keepWords(String text) =>
    text.replaceAll(RegExp(r'(?<=\S)(?=[가-힣])|(?<=[가-힣])(?=\S)'), '\u2060');

/// 문장을 보여주는 글. 화면 낭독기에는 원래 문장을 전한다.
class Prose extends StatelessWidget {
  const Prose(this.text, {super.key, this.style = AppText.body});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) =>
      Text(keepWords(text), semanticsLabel: text, style: style);
}

TextSpan proseSpan(String text, {TextStyle? style}) =>
    TextSpan(text: keepWords(text), semanticsLabel: text, style: style);

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.borderColor = AppColors.line,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final Color borderColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: borderColor, width: 2),
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );
}

class Heading extends StatelessWidget {
  const Heading(
    this.text, {
    super.key,
    this.style = AppText.heading,
    this.level = 3,
  });

  final String text;
  final TextStyle style;
  final int level;

  @override
  Widget build(BuildContext context) => Semantics(
    headingLevel: level,
    child: Prose(text, style: style),
  );
}

/// 지금 누를 단추. 한 화면에 하나만 두고 가로로 꽉 채운다.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.text, {super.key, this.onPressed, this.hint});

  final String text;
  final VoidCallback? onPressed;

  /// 처음 보는 사람에게 어디를 누를지 알려 주는 말.
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      if (hint case final hint?)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            Flexible(
              child: Prose(
                hint,
                style: AppText.strong.copyWith(color: AppColors.blue),
              ),
            ),
            const Icon(Icons.arrow_downward, size: 20, color: AppColors.blue),
          ],
        ),
      FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 60),
          textStyle: AppText.strong.copyWith(
            fontFamily: 'IBMPlexSansKR',
            fontSize: 18,
          ),
        ),
        child: Text(text, textAlign: TextAlign.center),
      ),
    ],
  );
}

/// 새 탭으로 여는 진짜 링크.
class WebLink extends StatelessWidget {
  const WebLink(this.text, this.url, {super.key});

  final String text;
  final String url;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Link(
      uri: Uri.parse(url),
      target: LinkTarget.blank,
      builder: (context, open) => TextButton(
        onPressed: open,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 44),
          alignment: Alignment.centerLeft,
          textStyle: AppText.body.copyWith(
            fontFamily: 'IBMPlexSansKR',
            decoration: TextDecoration.underline,
          ),
        ),
        child: Text(text),
      ),
    ),
  );
}

/// 첫 열은 이름, 나머지는 오른쪽에 맞춘 값인 표.
class ValueTable extends StatelessWidget {
  const ValueTable({super.key, required this.header, required this.rows});

  final List<String> header;
  final List<List<String>> rows;

  TableRow _row(List<String> cells, {bool isHeader = false}) => TableRow(
    decoration: BoxDecoration(
      border: Border(
        bottom: isHeader
            ? const BorderSide(color: AppColors.ink, width: 2)
            : const BorderSide(color: AppColors.line),
      ),
    ),
    children: [
      for (final (index, cell) in cells.indexed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            cell,
            textAlign: index == 0 ? TextAlign.left : TextAlign.right,
            style: isHeader
                ? AppText.label
                : index == 0
                ? AppText.body
                : AppText.strong,
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Table(
    children: [_row(header, isHeader: true), for (final row in rows) _row(row)],
  );
}

class TotalRow extends StatelessWidget {
  const TotalRow(this.kcal, {super.key});

  final String kcal;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      const Text('합계', style: AppText.body),
      Text.rich(
        TextSpan(
          text: kcal,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
          children: const [TextSpan(text: ' kcal', style: AppText.strong)],
        ),
      ),
    ],
  );
}
