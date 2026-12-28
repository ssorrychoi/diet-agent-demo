import 'package:flutter_test/flutter_test.dart';
import 'package:foodqr_demo/main.dart';
import 'package:material_ui/material_ui.dart';

Future<void> open(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const DemoApp());
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> readSteps(WidgetTester tester) async {
  await press(tester, find.text('다음: 에이전트가 한 일 보기'));
  await press(tester, find.text('다음: 내가 할 일 보기'));
}

const sizes = [
  ('PC', Size(1280, 900)),
  ('태블릿', Size(800, 1100)),
  ('휴대폰', Size(360, 740)),
];

void main() {
  for (final (name, size) in sizes) {
    testWidgets('$name에서 설명을 따라 네 건을 끝낸다', (tester) async {
      await open(tester, size);
      await press(tester, find.text('따라 하며 시작하기'));

      await readSteps(tester);
      await press(tester, find.text('등록하고 결과 보내기'));
      expect(find.bySemanticsLabel('회원에게 533.3 kcal를 보냈어요'), findsOneWidget);
      expect(find.text('실제 실행 기록'), findsOneWidget);
      await press(tester, find.text('다음: 2번째 식단 보기'));

      await readSteps(tester);
      await press(tester, find.text('이 제품으로 등록하고 보내기'));
      await press(tester, find.text('다음: 3번째 식단 보기'));

      expect(find.text('회원이 올린 것 (예시)'), findsOneWidget);
      await readSteps(tester);
      await press(tester, find.text('절반').first);
      await press(tester, find.text('확인하고 결과 보내기'));
      expect(find.bySemanticsLabel('회원에게 433.5 kcal를 보냈어요'), findsOneWidget);
      await press(tester, find.text('다음: 4번째 식단 보기'));

      await readSteps(tester);
      await press(tester, find.text('찾지 못했다고 보내기'));
      await press(tester, find.text('마무리 보기'));

      expect(find.text('기획서 PPT 내려받기'), findsOneWidget);
      expect(find.text('최재성'), findsOneWidget);
      expect(find.text('djaeseong.choi@gmail.com'), findsOneWidget);
      expect(find.textContaining('010-'), findsNothing);
      await press(tester, find.text('처음부터 다시 하기'));
      expect(find.text('식단 4건 중 1번째'), findsOneWidget);
    });

    testWidgets('$name에서 단계마다 파란 단추는 하나뿐이다', (tester) async {
      await open(tester, size);
      expect(find.byType(FilledButton), findsOneWidget);
      await press(tester, find.text('따라 하며 시작하기'));
      expect(find.byType(FilledButton), findsOneWidget);
      await press(tester, find.text('다음: 에이전트가 한 일 보기'));
      expect(find.byType(FilledButton), findsOneWidget);
      await press(tester, find.text('다음: 내가 할 일 보기'));
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('$name에서 설명 없이 업무함으로 네 건을 끝낸다', (tester) async {
      await open(tester, size);
      await press(tester, find.text('설명 없이 업무함 보기'));
      await press(tester, find.text('등록하고 결과 보내기'));
      await press(tester, find.text('다음 할 일: 값으로 찾기'));
      await press(tester, find.text('이 제품으로 등록하고 보내기'));
      await press(tester, find.text('다음 할 일: 먹은 양 확인'));
      await press(tester, find.text('확인하고 결과 보내기'));
      await press(tester, find.text('다음 할 일: 찾지 못한 값'));
      await press(tester, find.text('찾지 못했다고 보내기'));
      expect(find.text('4건을 모두 처리했습니다'), findsOneWidget);
    });
  }

  testWidgets('회원에게 이름을 물으면 기다린다고 알려 준다', (tester) async {
    await open(tester, const Size(1280, 900));
    await press(tester, find.text('따라 하며 시작하기'));
    await readSteps(tester);
    await press(tester, find.text('등록하고 결과 보내기'));
    await press(tester, find.text('다음: 2번째 식단 보기'));
    await readSteps(tester);
    await press(tester, find.text('회원에게 이름 묻기'));
    expect(find.bySemanticsLabel('회원에게 음식 이름을 물었어요'), findsOneWidget);
    expect(find.text('다음: 3번째 식단 보기'), findsOneWidget);
  });

  testWidgets('값을 직접 적으면 검산하고 등록 단추가 켜진다', (tester) async {
    await open(tester, const Size(1280, 900));
    await press(tester, find.text('설명 없이 업무함 보기'));
    await press(tester, find.bySemanticsLabel(RegExp('^농심 포테토칩 매콤까르보맛')));
    await press(tester, find.text('직접 찾은 값을 적기'));
    final button = find.widgetWithText(OutlinedButton, '적은 값으로 등록하고 보내기');
    expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
    for (final (index, value) in ['300', '40', '5', '13'].indexed) {
      await tester.enterText(find.byType(TextField).at(index), value);
    }
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('열량 검산 통과. 계산한 열량은 297 kcal입니다.'),
      findsOneWidget,
    );
    await press(tester, button);
    expect(find.text('300 kcal'), findsWidgets);
  });

  testWidgets('기다리는 식단에는 매니저가 누를 것이 없다', (tester) async {
    await open(tester, const Size(1280, 900));
    await press(tester, find.text('설명 없이 업무함 보기'));
    await press(tester, find.bySemanticsLabel(RegExp('^저녁에 피자 2조각')));
    expect(find.text('둘러보는 중입니다'), findsOneWidget);
    expect(find.text('등록하고 결과 보내기'), findsNothing);
  });
}
