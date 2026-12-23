import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/pgn_import.dart';

/// Text that another app shared with this one, until it has been handled.
final sharedPgnProvider = NotifierProvider<SharedPgn, String?>(SharedPgn.new);

class SharedPgn extends Notifier<String?> {
  static const channel = MethodChannel('blunderguard/share');

  @override
  String? build() {
    channel.setMethodCallHandler((call) async {
      if (call.method == 'shared') await _fetch();
    });
    ref.onDispose(() => channel.setMethodCallHandler(null));
    _fetch().ignore();
    return null;
  }

  Future<void> _fetch() async {
    final Uint8List? bytes;
    try {
      bytes = await channel.invokeMethod<Uint8List>('take');
    } on MissingPluginException {
      return; // Not on Android.
    }
    if (bytes != null && ref.mounted) state = decodePgn(bytes);
  }

  void clear() => state = null;
}
