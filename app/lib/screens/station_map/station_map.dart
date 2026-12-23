import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../l10n/app_text.dart';
import '../../navigation/level_flow.dart';
import '../../progress/progress.dart';
import '../../progress/progress_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/main_button.dart';
import '../../theme/number_style.dart';
import '../../wiring/game_content.dart';
import '../level/level_messages.dart';
import '../level/message_card.dart';
import '../shared/page_header.dart';
import 'map_layout.dart';
import 'map_painter.dart';
import 'map_place.dart';

/// All levels along the corridor of the station.
class StationMap extends StatefulWidget {
  const StationMap({required this.flow, required this.onBack, required this.onSettings, super.key});

  final LevelFlow flow;
  final VoidCallback onBack;
  final VoidCallback onSettings;

  @override
  State<StationMap> createState() => _StationMapState();
}

class _StationMapState extends State<StationMap> {
  static const _drawnWidth = 360.0;
  static const _mostGrowth = 1.3;
  static const _drawnRowGap = 120.0;

  final _presentKey = GlobalKey();
  int? _shownPresent;

  GameContent get _content => widget.flow.content;
  ProgressStore get _progress => widget.flow.progress;

  /// The number of the level to play now, or null when all are fixed.
  int? get _present {
    final id = _progress.presentLevel;
    return GameContent.levels.where((number) => GameContent.idOf(number) == id).firstOrNull;
  }

  /// Scrolls to the present level when the map opens, and when it changes.
  void _followPresent(int? present) {
    if (present == _shownPresent) return;
    _shownPresent = present;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final place = _presentKey.currentContext;
      if (place != null) Scrollable.ensureVisible(place, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.cobalt,
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _progress,
        builder: (context, _) {
          final present = _present;
          _followPresent(present);
          return Column(
            children: [
              PageHeader(
                art: _content.art,
                title: AppText.of(context).stationName,
                onBack: widget.onBack,
                action: HeaderButton(
                  art: _content.art,
                  icon: 'gear',
                  label: AppText.of(context).settings,
                  onPressed: widget.onSettings,
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: Center(child: _map(context, min(box.maxWidth, _drawnWidth * _mostGrowth), present)),
                  ),
                ),
              ),
              _damagedMessage(),
              if (present != null) _playButton(context, present),
            ],
          );
        },
      ),
    ),
  );

  Widget _map(BuildContext context, double width, int? present) {
    final scale = width / _drawnWidth;
    final titles = [
      for (final number in GameContent.levels) _content.text(number, Localizations.localeOf(context)).title,
    ];
    final isMirrored = Directionality.of(context) == TextDirection.rtl;
    final narrow = MapLayout(width: width, rowGap: _drawnRowGap * scale, isMirrored: isMirrored);
    final titleHeight = titles.map((title) => MapPlace.titleHeight(context, title, narrow.titleWidth)).reduce(max);
    final layout = MapLayout(
      width: width,
      rowGap: max(narrow.rowGap, MapPlace.heightWithoutTitle * scale + titleHeight),
      isMirrored: isMirrored,
    );
    return SizedBox(
      width: width,
      height: layout.height + titleHeight / 2,
      child: CustomPaint(
        painter: MapPainter(layout, lit: present ?? MapLayout.count),
        child: Stack(
          children: [
            for (final (index, number) in GameContent.levels.indexed)
              MapPlace.positioned(
                layout,
                index,
                Semantics(
                  sortKey: OrdinalSortKey(index.toDouble()),
                  child: MapPlace(
                    key: number == present ? _presentKey : null,
                    art: _content.art,
                    number: number,
                    title: titles[index],
                    look: _lookOf(number, present),
                    isTidy: _levelOf(number).isTidy,
                    hasBolt: number == (present ?? GameContent.levels.last),
                    angle: layout.angleAt(index),
                    scale: scale,
                    onTap: () => widget.flow.open(context, number),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  LevelProgress _levelOf(int number) => _progress.level(GameContent.idOf(number));

  PlaceLook _lookOf(int number, int? present) {
    if (_levelOf(number).isDone) return PlaceLook.fixed;
    if (number == present) return PlaceLook.present;
    return _progress.isUnlocked(GameContent.idOf(number)) ? PlaceLook.open : PlaceLook.locked;
  }

  Widget _damagedMessage() => ValueListenableBuilder(
    valueListenable: widget.flow.damaged,
    builder: (context, damaged, _) {
      if (damaged == null) return const SizedBox.shrink();
      final message = LevelMessage(AppText.of(context).levelBroken);
      return MessageCard(message: message, spoken: message.text, art: _content.art);
    },
  );

  Widget _playButton(BuildContext context, int number) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SizedBox(
        width: double.infinity,
        child: MainButton(
          label: fill(AppText.of(context).playLevel, {'n': number}, NumberStyleScope.of(context)),
          onPressed: () => widget.flow.open(context, number),
        ),
      ),
    ),
  );
}
