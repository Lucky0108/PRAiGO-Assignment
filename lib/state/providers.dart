import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hangout_store.dart';
import '../models/hangout.dart';

/// Where hangouts are saved. Tests replace this with an in-memory version.
final hangoutStoreProvider = Provider<HangoutStore>(
  (ref) => PhoneHangoutStore(),
);

/// The student using this phone. There is no login, so it is always "You".
final currentStudentProvider = Provider<Student>(
  (ref) => const Student(id: 'me', name: 'You'),
);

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
