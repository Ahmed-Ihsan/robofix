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

  /// The setting of [node] that a tap on its icon changes, such as the
  /// direction of a turn. Null when the level offers one value or none.
  String? choiceOf(Node node) => controller.specs[node.type]?.fields
      .whereType<ChoiceField>()
      .where((field) => controller.allowedValues(node.type, field).length > 1)
      .firstOrNull
      ?.name;

  /// Selects a block, or deselects it if it is selected.
  void toggle(Node node) => controller.select(controller.selectedId == node.id ? null : node.id);

  bool showsToolsFor(Node node) => controller.selectedId == node.id && !controller.isLocked;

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
