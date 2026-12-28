import 'package:material_ui/material_ui.dart';

/// 음식 사진 대신 쓰는 그림. 밥, 배추김치, 붉은 국물 음식이 놓인 밥상이다.
class MealPicture extends StatelessWidget {
  const MealPicture({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: '밥, 배추김치, 붉은 국물 음식이 놓인 밥상 그림',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: const AspectRatio(
        aspectRatio: 320 / 210,
        child: CustomPaint(painter: _TablePainter()),
      ),
    ),
  );
}

class _TablePainter extends CustomPainter {
  const _TablePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320, size.height / 210);
    Paint fill(int color) => Paint()..color = Color(color);
    void circle(double x, double y, double r, int color) =>
        canvas.drawCircle(Offset(x, y), r, fill(color));

    canvas.drawRect(const Rect.fromLTWH(0, 0, 320, 210), fill(0xFFC9A777));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(14, 14, 292, 182),
        const Radius.circular(14),
      ),
      fill(0xFF8A6238),
    );

    // 밥
    circle(88, 122, 56, 0xFFF7F7F4);
    circle(88, 122, 46, 0xFFDADAD2);
    circle(88, 122, 44, 0xFFFFFFFF);
    for (final (x, y) in const [
      (70.0, 108.0),
      (96.0, 102.0),
      (108.0, 126.0),
      (82.0, 134.0),
      (66.0, 128.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 14, height: 8),
        fill(0xFFE9E9E1),
      );
    }

    // 붉은 국물 음식
    circle(222, 118, 66, 0xFF2A2522);
    circle(222, 118, 54, 0xFFC43D1B);
    for (final piece in const [
      Rect.fromLTWH(196, 92, 24, 18),
      Rect.fromLTWH(228, 116, 24, 18),
      Rect.fromLTWH(200, 128, 20, 16),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(piece, const Radius.circular(3)),
        fill(0xFFF6EBD8),
      );
    }
    circle(240, 94, 5, 0xFF4E8A3A);
    circle(186, 116, 5, 0xFF4E8A3A);
    circle(226, 150, 5, 0xFF4E8A3A);

    // 배추김치
    circle(146, 46, 26, 0xFFF7F7F4);
    final kimchi = Path()
      ..moveTo(128, 48)
      ..relativeQuadraticBezierTo(8, -16, 18, -8)
      ..relativeQuadraticBezierTo(12, -8, 18, 8)
      ..relativeQuadraticBezierTo(-8, 14, -18, 10)
      ..relativeQuadraticBezierTo(-12, 4, -18, -10)
      ..close();
    canvas.drawPath(kimchi, fill(0xFFD2502A));
    canvas.drawRect(const Rect.fromLTWH(136, 44, 20, 4), fill(0xFFF5D9B8));
  }

  @override
  bool shouldRepaint(_TablePainter oldDelegate) => false;
}
