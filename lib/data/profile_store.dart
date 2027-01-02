import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

/// Where the student's profile is kept between launches.
abstract interface class ProfileStore {
  Future<Profile?> load();

  Future<void> save(Profile profile);
}

class PhoneProfileStore implements ProfileStore {
  static const key = 'profile';

  final _prefs = SharedPreferencesAsync();

  @override
  Future<Profile?> load() async {
    final saved = await _prefs.getString(key);
    if (saved == null) return null;
    try {
      return Profile.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Profile profile) =>
      _prefs.setString(key, jsonEncode(profile.toJson()));
}
