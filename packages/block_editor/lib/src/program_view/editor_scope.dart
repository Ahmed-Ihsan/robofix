import 'package:flutter/widgets.dart';
import 'package:program_model/program_model.dart';

import '../controller/editor_controller.dart';
import '../theme/editor_theme.dart';

/// Gives the parts of the program view their controller and theme. They
/// rebuild when the controller changes.
class EditorScope extends InheritedNotifier<EditorController> {
  const EditorScope({
    required EditorController controller,
    required this.theme,
    required this.headerKeys,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  final EditorTheme theme;

  /// Finds the top row of a block on the screen, to scroll to it.
  final HeaderKeys headerKeys;

  EditorController get controller => notifier!;

  /// Selects a block, or deselects it if it is selected.
  void toggle(Node node) => controller.select(controller.selectedId == node.id ? null : node.id);

  static EditorScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EditorScope>()!;

  @override
  bool updateShouldNotify(EditorScope oldWidget) => oldWidget.theme != theme || super.updateShouldNotify(oldWidget);
}

/// One key for each block that has been shown.
final class HeaderKeys {
  final _keys = <String, GlobalKey>{};

  GlobalKey of(String nodeId) => _keys[nodeId] ??= GlobalKey(debugLabel: nodeId);

  BuildContext? contextOf(String nodeId) => _keys[nodeId]?.currentContext;
}
