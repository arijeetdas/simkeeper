import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Text shared into SIMKeeper from other apps.
///
/// Android: the Share sheet and the text-selection "SIMKeeper" action, via a
/// small native channel in `MainActivity.kt`.
///
/// iOS: receiving shared text needs a Share Extension target, which must be
/// created and signed in Xcode (see docs/LIMITATIONS.md). Until then iOS users paste the
/// SMS text into the import screen; the app never reads the SMS inbox on
/// either platform.
class ShareIntentService {
  static const _method = MethodChannel('simkeeper/share');
  static const _events = EventChannel('simkeeper/share/events');

  bool get isSupported => Platform.isAndroid;

  /// Text that launched the app, if any (consumed on first read).
  Future<String?> takeInitialText() async {
    if (!isSupported) return null;
    try {
      return await _method.invokeMethod<String>('takeInitialText');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Text shared while the app is already running.
  Stream<String> get incoming {
    if (!isSupported) return const Stream.empty();
    return _events
        .receiveBroadcastStream()
        .where((e) => e is String && e.isNotEmpty)
        .cast<String>();
  }
}
