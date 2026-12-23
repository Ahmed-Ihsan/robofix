import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// A full blue page: a picture, a big title, a few words, and what to do next.
///
/// The words scroll when there is little room. The buttons stay in view.
class BluePage extends StatelessWidget {
  const BluePage({
    required this.picture,
    required this.title,
    required this.words,
    required this.buttons,
    this.titleSize = 44,
    this.top,
    super.key,
  });

  static const _twoColumns = 560.0;

  /// The title is big already. Growing it as much as the text would break its
  /// words apart.
  static const _mostTitleScale = 1.2;

  final Widget picture;
  final String title;
  final double titleSize;
  final List<Widget> words;
  final List<Widget> buttons;

  /// Small buttons above everything else.
  final Widget? top;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.cobalt,
    body: SafeArea(
      child: Column(
        children: [
          ?top,
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) =>
                  box.maxWidth > box.maxHeight && box.maxWidth >= _twoColumns ? _wide() : _upright(),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _upright() => Column(
    children: [
      Expanded(
        child: _Centred(
          children: [
            ExcludeSemantics(child: picture),
            const SizedBox(height: 22),
            ..._text(),
          ],
        ),
      ),
      _buttons(),
    ],
  );

  Widget _wide() => Row(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ExcludeSemantics(
            child: FittedBox(fit: BoxFit.scaleDown, child: picture),
          ),
        ),
      ),
      Expanded(
        child: Column(
          children: [
            Expanded(child: _Centred(children: _text())),
            _buttons(),
          ],
        ),
      ),
    ],
  );

  List<Widget> _text() => [
    Semantics(
      header: true,
      namesRoute: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: _mostTitleScale,
        child: _Title(title, size: titleSize),
      ),
    ),
    ...words,
  ];

  Widget _buttons() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(spacing: 10, crossAxisAlignment: CrossAxisAlignment.stretch, children: buttons),
    ),
  );
}

/// A big title that gets smaller when a word is wider than the page. A broken
/// Arabic word cannot be read.
class _Title extends StatelessWidget {
  const _Title(this.title, {required this.size});

  final String title;
  final double size;

  TextStyle _style(double size) => TextStyle(
    fontFamily: titleFamily,
    fontFamilyFallback: titleFallback,
    fontSize: size,
    height: 1.25,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
  );

  double _widestWord(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: title.split(' ').join('\n'), style: DefaultTextStyle.of(context).style.merge(_style(size))),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // A little less, so that rounding cannot break the word.
      final fit = min(1, (box.maxWidth - 1) / _widestWord(context));
      return Text(title, textAlign: TextAlign.center, style: _style(size * fit));
    },
  );
}

/// A few words on a blue page.
class BluePageText extends StatelessWidget {
  const BluePageText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 17, color: AppColors.onCobalt),
    ),
  );
}

/// In the middle if it fits, and scrolling if it does not.
class _Centred extends StatelessWidget {
  const _Centred({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: double.infinity),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: children),
      ),
    ),
  );
}
