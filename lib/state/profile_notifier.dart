import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profile.dart';
import 'providers.dart';

/// The profile of the student using this phone.
final profileProvider = AsyncNotifierProvider<ProfileNotifier, Profile>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<Profile> {
  @override
  Future<Profile> build() async =>
      await ref.watch(profileStoreProvider).load() ?? const Profile();

  Future<void> saveAgain() => save(state.requireValue);

  Future<void> save(Profile profile) {
    state = AsyncData(profile);
    return ref
        .read(saveFailedProvider.notifier)
        .watch('profile', () => ref.read(profileStoreProvider).save(profile));
  }
}
