import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hangout_store.dart';
import '../data/profile_store.dart';
import '../data/sample_campus.dart';
import '../models/hangout.dart';
import '../models/profile.dart';
import 'profile_notifier.dart';

/// Where hangouts are saved. Tests replace this with an in-memory version.
final hangoutStoreProvider = Provider<HangoutStore>(
  (ref) => PhoneHangoutStore(),
);

final profileStoreProvider = Provider<ProfileStore>(
  (ref) => PhoneProfileStore(),
);

/// Everyone else on campus. Tests replace this with one where nobody moves.
final sampleCampusProvider = Provider<SampleCampus>(
  (ref) => const SampleCampus(),
);

/// The student using this phone, as others see them.
final currentStudentProvider = Provider<Student>(
  (ref) => (ref.watch(profileProvider).value ?? const Profile()).asStudent(),
);

/// Whether the last save failed, so the screen can say so.
final saveFailedProvider = NotifierProvider<SaveFailed, bool>(SaveFailed.new);

class SaveFailed extends Notifier<bool> {
  @override
  bool build() => false;

  /// Runs [save] and remembers whether it worked.
  Future<void> watch(Future<void> Function() save) async {
    try {
      await save();
      state = false;
    } catch (_) {
      state = true;
    }
  }
}

/// Reads the time. Tests replace this so they never depend on the real clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current time for the screen, refreshed every 15 seconds so that
/// "in 20 min" counts down and hangouts drop off the feed when they start.
final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

class NowNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final timer = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
    ref.onDispose(timer.cancel);
    return ref.watch(clockProvider)();
  }

  void refresh() => state = ref.read(clockProvider)();
}
