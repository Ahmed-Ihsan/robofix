import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/number_style.dart';
import 'map_layout.dart';

enum PlaceLook { fixed, present, open, locked }

/// One level on the map, with its title below.
class MapPlace extends StatelessWidget {
  const MapPlace({
    required this.art,
    required this.number,
    required this.title,
    required this.look,
    required this.isTidy,
    required this.hasBolt,
    required this.angle,
    required this.scale,
    required this.onTap,
    super.key,
  });

  static const _width = 58.0;
  static const _height = 60.0;
  static const _titleGap = 5.0;
  static const _titlePadding = 3.0;
  static const _roomBelow = 12.0;

  /// Titles share a narrow map. Growing them more would break their words.
  static const _mostTitleScale = 1.4;

  /// From one row to the next, before the title is added.
  static const heightWithoutTitle = _height + _titleGap + 2 * _titlePadding + _roomBelow;

  static const _titleStyle = TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.3);

  final VectorArt art;
  final int number;
  final String title;
  final PlaceLook look;
  final bool isTidy;
  final bool hasBolt;

  /// Where Bolt looks, clockwise from the right.
  final double angle;
  final double scale;
  final VoidCallback onTap;

  static Widget positioned(MapLayout layout, int index, Widget place) {
    final centre = layout.centreOf(index);
    return Positioned(
      left: centre.dx - layout.titleWidth / 2,
      top: centre.dy - _height / 2 * layout.scale,
      width: layout.titleWidth,
      child: place,
    );
  }

  static double titleHeight(BuildContext context, String title, double width) {
    final painter = TextPainter(
      text: TextSpan(text: title, style: DefaultTextStyle.of(context).style.merge(_titleStyle)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _mostTitleScale),
    )..layout(maxWidth: width - 2 * _titlePadding);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final onTap = look == PlaceLook.locked ? null : this.onTap;
    return Semantics(
      key: ValueKey('level $number'),
      container: true,
      button: true,
      enabled: onTap != null,
      label: _label(context),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            _square(context),
            SizedBox(height: _titleGap * scale),
            _title(context),
          ],
        ),
      ),
    );
  }

  String _label(BuildContext context) {
    final text = AppText.of(context);
    final words = switch (look) {
      PlaceLook.fixed => text.levelDone,
      PlaceLook.locked => text.levelLocked,
      PlaceLook.present || PlaceLook.open => text.levelWithTitle,
    };
    final label = fill(words, {'n': number, 'title': title}, NumberStyleScope.of(context));
    return isTidy ? '$label. ${text.a11yTidy}' : label;
  }

  Widget _square(BuildContext context) {
    final (top, edge) = switch (look) {
      PlaceLook.fixed => (AppColors.white, const Color(0xFFA9BDEC)),
      PlaceLook.present => (AppColors.marigold, AppColors.amber),
      PlaceLook.open => (AppColors.floor, const Color(0xFF8FA6E6)),
      PlaceLook.locked => (const Color(0xFF17307F), const Color(0xFF102463)),
    };
    return SizedBox(
      width: _width * scale,
      height: _height * scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.only(bottom: 4 * scale),
            decoration: BoxDecoration(color: edge, borderRadius: _corners),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: top, borderRadius: _corners),
              child: _inside(context),
            ),
          ),
          if (isTidy) PositionedDirectional(end: -8 * scale, top: -8 * scale, child: _star()),
        ],
      ),
    );
  }

  BorderRadius get _corners => BorderRadius.circular(18 * scale);

  Widget _inside(BuildContext context) {
    if (hasBolt) {
      return Transform.rotate(
        angle: angle,
        child: VectorPicture(art, 'bolt_top', size: 50 * scale),
      );
    }
    if (look == PlaceLook.locked) return VectorIcon(art, 'lock', color: const Color(0xFF8FA6E6), size: 26 * scale);
    return Text(
      showDigits('$number', NumberStyleScope.of(context)),
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontFamily: titleFamily,
        fontFamilyFallback: titleFallback,
        fontSize: 25 * scale,
        height: 1.2,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
    );
  }

  Widget _star() => Container(
    width: 27 * scale,
    height: 27 * scale,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.marigold,
      border: Border.all(color: AppColors.cobalt, width: 3 * scale),
    ),
    child: VectorIcon(art, 'tidy', color: AppColors.ink, size: 16 * scale),
  );

  Widget _title(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: _titlePadding, vertical: _titlePadding),
    decoration: BoxDecoration(
      color: look == PlaceLook.locked ? AppColors.cobalt : AppColors.deep,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      title,
      textAlign: TextAlign.center,
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _mostTitleScale),
      style: _titleStyle.copyWith(color: look == PlaceLook.locked ? const Color(0xFFC3D1F8) : AppColors.white),
    ),
  );
}
