import 'package:material_ui/material_ui.dart';

void main() => runApp(const RoboFixApp());

/// The screens are added in milestones M2 to M4.
class RoboFixApp extends StatelessWidget {
  const RoboFixApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'RoboFix',
    home: Scaffold(body: Center(child: Text('RoboFix'))),
  );
}
