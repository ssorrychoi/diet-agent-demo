import 'package:material_ui/material_ui.dart';

import 'demo_state.dart';
import 'inbox_view.dart';
import 'intro_view.dart';
import 'tutorial_view.dart';

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  final _state = DemoState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => switch (_state.view) {
          DemoView.intro => IntroView(state: _state),
          DemoView.tutorial => TutorialView(state: _state),
          DemoView.inbox => InboxView(state: _state),
        },
      ),
    ),
  );
}
