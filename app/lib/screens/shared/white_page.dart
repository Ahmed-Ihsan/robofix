import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../theme/app_colors.dart';
import 'page_header.dart';

/// A plain page to read or to change something. It scrolls when it is long.
class WhitePage extends StatelessWidget {
  const WhitePage({required this.art, required this.title, required this.children, super.key});

  static const _mostWidth = 600.0;

  final VectorArt art;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    // The clock and the battery are dark on white.
    value: SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              art: art,
              title: title,
              color: AppColors.ink,
              onBack: () {
                if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context);
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _mostWidth),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
