import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:game_scene/game_scene.dart';
import 'package:material_ui/material_ui.dart' show SelectableText, showLicensePage;

import '../../l10n/app_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/number_style.dart';
import '../../wiring/outside_links.dart';
import '../shared/setting_row.dart';
import '../shared/white_page.dart';
import 'grown_up_check.dart';

/// Answers to what parents ask first.
class ParentsPage extends StatefulWidget {
  const ParentsPage({
    required this.art,
    this.privacyPolicy = OutsideLinks.privacyPolicy,
    this.contact = OutsideLinks.contact,
    this.openLink = openOutside,
    this.random,
    super.key,
  });

  final VectorArt art;
  final Uri? privacyPolicy;
  final Uri? contact;
  final OpenLink openLink;

  /// Chooses the questions.
  final Random? random;

  @override
  State<ParentsPage> createState() => _ParentsPageState();
}

class _ParentsPageState extends State<ParentsPage> {
  /// The link that could not be opened.
  Uri? _failed;

  Future<void> _open(Uri link) async {
    if (!ModalRoute.of(context)!.isCurrent) return;
    final isAllowed = await askGrownUp(context, random: widget.random);
    if (!isAllowed || !mounted) return;
    setState(() => _failed = null);
    final hasOpened = await widget.openLink(link);
    if (mounted && !hasOpened) setState(() => _failed = link);
  }

  void _showLicences() {
    if (!ModalRoute.of(context)!.isCurrent) return;
    showLicensePage(context: context, applicationName: AppText.of(context).appTitle);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return WhitePage(
      art: widget.art,
      title: text.forParents,
      children: [
        ..._words(text.parentsLearnTitle, text.parentsLearnBody),
        ..._words(text.parentsPrivacyTitle, text.parentsPrivacyBody),
        ..._words(text.parentsHelpTitle, text.parentsHelpBody),
        const SizedBox(height: 20),
        if (widget.privacyPolicy case final link?) _row(text.privacyPolicy, 'out', () => _open(link)),
        if (widget.contact case final link?) _row(text.contactUs, 'out', () => _open(link)),
        _row(text.licences, 'next', _showLicences),
        if (_failed case final link?) _failedMessage(text, link),
      ],
    );
  }

  List<Widget> _words(String title, String body) => [
    const SizedBox(height: 14),
    Semantics(
      header: true,
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: titleFamily,
          fontFamilyFallback: titleFallback,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    const SizedBox(height: 4),
    Text(body, style: const TextStyle(color: AppColors.soft)),
  ];

  Widget _row(String label, String endIcon, VoidCallback onTap) =>
      SettingRow(art: widget.art, label: label, endIcon: endIcon, onTap: onTap);

  /// The address can be copied. It keeps its own digits and direction.
  Widget _failedMessage(AppText text, Uri link) {
    final address = link.scheme == 'mailto' ? link.path : '$link';
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Semantics(
        liveRegion: true,
        child: SelectableText(fill(text.linkFailed, {'address': '\u2066$address\u2069'}, NumberStyle.western)),
      ),
    );
  }
}
