import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/hangout.dart';

/// Where hangouts are kept between launches.
///
/// The rest of the app only knows about this interface, so a real backend can
/// replace the phone's storage without touching the screens or the rules.
abstract interface class HangoutStore {
  /// Everything saved, or null if nothing usable has been saved yet.
  Future<List<Hangout>?> load();

  Future<void> save(List<Hangout> hangouts);
}

class PhoneHangoutStore implements HangoutStore {
  static const key = 'hangouts';

  final _prefs = SharedPreferencesAsync();

  @override
  Future<List<Hangout>?> load() async {
    final saved = await _prefs.getString(key);
    if (saved == null) return null;
    try {
      return [
        for (final json in jsonDecode(saved) as List)
          Hangout.fromJson(json as Map<String, dynamic>),
      ];
    } catch (_) {
      // Data from an older version or a half-finished write. Starting fresh
      // is better than an app that won't open.
      return null;
    }
  }

  @override
  Future<void> save(List<Hangout> hangouts) => _prefs.setString(
    key,
    jsonEncode([for (final hangout in hangouts) hangout.toJson()]),
  );
}
