import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Null until the addresses are known. Their rows are then not shown.
abstract final class OutsideLinks {
  static const Uri? privacyPolicy = null;
  static const Uri? contact = null;
}

/// Returns false when nothing can open the link.
typedef OpenLink = Future<bool> Function(Uri link);

/// Opens a link in the phone's own browser or mail app. Web pages would open
/// inside the game otherwise.
Future<bool> openOutside(Uri link, {Future<bool> Function(Uri link, {LaunchMode mode}) launch = launchUrl}) async {
  try {
    return await launch(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}
