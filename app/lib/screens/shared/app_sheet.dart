import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show showModalBottomSheet;

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Opens [builder]'s [AppSheet] over the bottom of the screen.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: const Color(0x00000000),
  barrierColor: AppColors.ink.withValues(alpha: 0.72),
  elevation: 0,
  builder: builder,
);

/// A white sheet. Its [body] scrolls when there is little room, and its
/// [buttons] always stay in view.
class AppSheet extends StatelessWidget {
  const AppSheet({required this.title, required this.body, required this.buttons, this.picture, this.top, super.key});

  /// Below this height the picture would leave too little room for the words.
  static const _heightForPicture = 480.0;
  static const _pictureAbove = 68.0;

  final String title;
  final List<Widget> body;
  final List<Widget> buttons;

  /// Stands on the edge of the sheet.
  final Widget? picture;

  /// Above the title. It does not scroll.
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final picture = MediaQuery.sizeOf(context).height < _heightForPicture ? null : this.picture;
    final sheet = DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      // The white goes behind the navigation bar and the keyboard, but the
      // buttons do not.
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, picture == null ? 24 : 38, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (top case final top?) ...[top, const SizedBox(height: 14)],
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(header: true, child: Text(title, style: _titleStyle)),
                      const SizedBox(height: 8),
                      ...body,
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...buttons,
            ],
          ),
        ),
      ),
    );
    if (picture == null) return sheet;
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _pictureAbove),
          child: sheet,
        ),
        PositionedDirectional(top: 0, start: 20, child: ExcludeSemantics(child: picture)),
      ],
    );
  }

  static const _titleStyle = TextStyle(
    fontFamily: titleFamily,
    fontFamilyFallback: titleFallback,
    fontSize: 24,
    fontWeight: FontWeight.w800,
  );
}
