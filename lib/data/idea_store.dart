import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/idea.dart';

/// Where ideas are kept between launches.
abstract interface class IdeaStore {
  /// Everything saved, or null if nothing usable has been saved yet.
  Future<List<Idea>?> load();

  Future<void> save(List<Idea> ideas);
}

class PhoneIdeaStore implements IdeaStore {
  static const key = 'ideas';

  final _prefs = SharedPreferencesAsync();

  @override
  Future<List<Idea>?> load() async {
    final saved = await _prefs.getString(key);
    if (saved == null) return null;
    try {
      return [
        for (final json in jsonDecode(saved) as List)
          Idea.fromJson(json as Map<String, dynamic>),
      ];
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(List<Idea> ideas) =>
      _prefs.setString(key, jsonEncode([for (final i in ideas) i.toJson()]));
}
