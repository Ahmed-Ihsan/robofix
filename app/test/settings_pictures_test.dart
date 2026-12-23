import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robofix/l10n/app_text.dart';
import 'package:robofix/progress/progress.dart';
import 'package:robofix/screens/settings/settings_screen.dart';
import 'package:robofix/wiring/game_content.dart';

import 'support/app.dart';
import 'support/art.dart';

/// Compare new pictures with "Settings" in the approved screens.
void main() {
  late GameContent content;
  setUpAll(() async => content = await GameContent.load(rootBundle));

  for (final language in ['en', 'ar']) {
    testWidgets('pictures in $language', (tester) async {
      Future<void> compare(String name) =>
          expectLater(find.byType(WidgetsApp), matchesGoldenFile('goldens/settings_${name}_$language.png'));
      final progress = newProgress(const Progress(settings: Settings(lessMovement: true)));
      await pumpPhone(
        tester,
        SettingsScreen(art: content.art, progress: progress, onErased: () {}),
        language: language,
      );
      final text = AppText.of(tester.element(find.byType(SettingsScreen)));
      await compare('page');
      await tester.tap(find.text(text.language));
      await tester.pumpAndSettle();
      await compare('choices');
      await tester.tap(find.text(text.cancel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text.eraseProgress));
      await tester.pumpAndSettle();
      await compare('erase');
    });
  }
}
