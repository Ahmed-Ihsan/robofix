import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show InkWell, Material;

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/main_button.dart';
import '../shared/app_sheet.dart';

/// One thing to choose, in a record so that null can be chosen too.
typedef Choice<T> = ({T value, String label});

/// Returns the choice, or null when nothing was chosen.
Future<Choice<T>?> showChoices<T>(
  BuildContext context, {
  required VectorArt art,
  required String Function(AppText text) title,
  required List<Choice<T>> Function(AppText text) choices,
  required T present,
}) => showAppSheet<Choice<T>>(context, (context) {
  final text = AppText.of(context);
  void close([Choice<T>? choice]) {
    if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context, choice);
  }

  return AppSheet(
    title: title(text),
    body: [
      for (final choice in choices(text))
        _ChoiceRow(art: art, label: choice.label, isChosen: choice.value == present, onTap: () => close(choice)),
    ],
    buttons: [QuietButton(label: text.cancel, onPressed: close)],
  );
});

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.art, required this.label, required this.isChosen, required this.onTap});

  final VectorArt art;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    inMutuallyExclusiveGroup: true,
    checked: isChosen,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: Material(
      color: isChosen ? AppColors.bench : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: TextStyle(fontWeight: isChosen ? FontWeight.w700 : FontWeight.w500)),
              ),
              if (isChosen) VectorIcon(art, 'check', color: AppColors.loop),
            ],
          ),
        ),
      ),
    ),
  );
}
