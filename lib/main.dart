import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_page.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 화면 낭독기와 브라우저의 글자 찾기가 처음부터 되도록 한다.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '식단 분석 에이전트 데모',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: const DemoPage(),
  );
}
