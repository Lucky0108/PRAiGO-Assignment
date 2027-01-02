import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../state/profile_notifier.dart';
import '../state/providers.dart';
import '../widgets/hangout_actions.dart';
import 'feed_screen.dart';
import 'hangout_form_screen.dart';
import 'my_hangouts_screen.dart';
import 'profile_screen.dart';

/// The three tabs, and the things that go on behind all of them.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _profileTab = 2;

  int _tab = 0;
  int _campusStep = 0;
  late final Timer _campusTimer;

  @override
  void initState() {
    super.initState();
    // Stands in for updates that a server would send.
    _campusTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => ref.read(hangoutsProvider.notifier).campusMoves(_campusStep++),
    );
  }

  @override
  void dispose() {
    _campusTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(hangoutsProvider, (before, after) {
      final guests = newGuests(
        before?.value ?? const [],
        after.value ?? const [],
        ref.read(currentStudentProvider),
      );
      if (guests.isNotEmpty) {
        say(ScaffoldMessenger.of(context), guests.join('\n'));
      }
    });
    final profile = ref.watch(profileProvider).value;
    final needsName = profile != null && !profile.hasName;

    return Scaffold(
      // Keeps every tab alive, so half-typed text isn't lost.
      body: IndexedStack(
        index: _tab,
        children: const [FeedScreen(), MyHangoutsScreen(), ProfileScreen()],
      ),
      floatingActionButton: _tab == _profileTab
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const HangoutFormScreen(),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Start a hangout'),
            ),
      // The warning sits down here so the Start button floats above it.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ref.watch(saveFailedProvider).isNotEmpty) const _SaveFailedBar(),
          NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (tab) => setState(() => _tab = tab),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.bolt_outlined),
                selectedIcon: Icon(Icons.bolt_rounded),
                label: 'Now',
              ),
              const NavigationDestination(
                icon: Icon(Icons.event_note_outlined),
                selectedIcon: Icon(Icons.event_note_rounded),
                label: 'My hangouts',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: needsName,
                  child: const Icon(Icons.person_outline_rounded),
                ),
                selectedIcon: const Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SaveFailedBar extends ConsumerWidget {
  const _SaveFailedBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                "Your last change couldn't be saved on this phone.",
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: colors.onErrorContainer,
              ),
              onPressed: () {
                ref.read(hangoutsProvider.notifier).saveAgain();
                ref.read(profileProvider.notifier).saveAgain();
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
