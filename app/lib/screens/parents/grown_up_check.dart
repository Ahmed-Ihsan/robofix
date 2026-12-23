import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show InputDecoration, Material, OutlineInputBorder, TextField;

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/main_button.dart';
import '../../theme/number_style.dart';
import '../shared/app_sheet.dart';
import 'number_question.dart';

/// Asks before something opens outside the game. It slows children down, but
/// does not prove anybody's age.
Future<bool> askGrownUp(BuildContext context, {Random? random}) async =>
    await showAppSheet<bool>(context, (_) => GrownUpCheck(random: random ?? Random())) ?? false;

class GrownUpCheck extends StatefulWidget {
  const GrownUpCheck({required this.random, super.key});

  final Random random;

  @override
  State<GrownUpCheck> createState() => _GrownUpCheckState();
}

class _GrownUpCheckState extends State<GrownUpCheck> {
  static const _mostDigits = 6;

  // The digits would change their places in an Arabic line otherwise.
  static const _leftToRight = '\u202D';
  static const _end = '\u202C';

  final _answer = TextEditingController();
  final _focus = FocusNode();
  late NumberQuestion _question = NumberQuestion.random(widget.random);
  bool _wasWrong = false;

  @override
  void dispose() {
    _answer.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _check() {
    if (!ModalRoute.of(context)!.isCurrent) return;
    if (_question.accepts(_answer.text)) return Navigator.pop(context, true);
    _answer.clear();
    _focus.requestFocus();
    setState(() {
      _question = NumberQuestion.random(widget.random, previous: _question);
      _wasWrong = true;
    });
  }

  void _cancel() {
    if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return AppSheet(
      title: text.gateTitle,
      body: [
        Semantics(liveRegion: true, child: Text(_wasWrong ? text.gateWrong : text.gateBody)),
        const SizedBox(height: 12),
        _sum(context),
        const SizedBox(height: 12),
        _field(),
      ],
      buttons: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: QuietButton(label: text.cancel, onPressed: _cancel),
            ),
            Expanded(
              child: MainButton(label: text.continueLabel, onPressed: _check),
            ),
          ],
        ),
      ],
    );
  }

  String get _sumText => '${_question.first} × ${_question.second} = ?';

  Widget _sum(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.bench, borderRadius: BorderRadius.circular(16)),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '$_leftToRight${showDigits(_sumText, NumberStyleScope.of(context))}$_end',
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          fontFamily: titleFamily,
          fontFamilyFallback: titleFallback,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
    ),
  );

  Widget _field() => Material(
    color: AppColors.white,
    child: Semantics(
      label: _sumText,
      child: TextField(
        controller: _answer,
        focusNode: _focus,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [LengthLimitingTextInputFormatter(_mostDigits)],
        onSubmitted: (_) => _check(),
        // The keyboard stays open for the next question.
        onEditingComplete: () {},
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      ),
    ),
  );
}
