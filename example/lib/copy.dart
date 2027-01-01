import 'package:flutter/services.dart';

/// Copies [text]. Completes with false when a browser refuses.
Future<bool> copy(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  } on PlatformException {
    return false;
  }
}
