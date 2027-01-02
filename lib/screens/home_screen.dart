import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/idea.dart';
import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../state/home_tabs.dart';
import '../state/ideas_notifier.dart';
import '../state/profile_notifier.dart';
import '../state/providers.dart';
import '../widgets/backdrop.dart';
import '../widgets/hangout_actions.dart';
import '../widgets/home_bar.dart';
import '../widgets/look.dart';
import '../widgets/pop_idea_sheet.dart';
import 'discover_screen.dart';
import 'hangout_form_screen.dart';
import 'profile_screen.dart';
import 'your_plans_screen.dart';

/// The three tabs, and the things that go on behind all of them.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _campusStep = 0;
  late final Timer _campusTimer;

  @override
  void initState() {
    super.initState();
    // Stands in for updates that a server would send.
    _campusTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      ref.read(hangoutsProvider.notifier).campusMoves(_campusStep);
      ref.read(ideasProvider.notifier).campusMoves(_campusStep);
      _campusStep++;
    });
  }

  @override
  void dispose() {
    _campusTimer.cancel();
    super.dispose();
  }

  /// Says so when someone joins your plan, or an idea you like is ready.
  void _listenForNews() {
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
    ref.listen(ideasProvider, (before, after) {
      final ready = newlyReady(
        before?.value ?? const [],
        after.value ?? const [],
        ref.read(currentStudentProvider),
      ).firstOrNull;
      if (ready == null) return;
      say(
        ScaffoldMessenger.of(context),
        '${ready.title} has enough people',
        action: SnackBarAction(
          label: 'Plan it',
          onPressed: () => _openForm(ready),
        ),
      );
    });
  }

  void _openForm([Idea? idea]) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => HangoutFormScreen(idea: idea)),
  );

  @override
  Widget build(BuildContext context) {
    _listenForNews();
    final tab = ref.watch(homeTabProvider);
    final profile = ref.watch(profileProvider).value;
    final addsIdea =
        tab == HomeTab.discover &&
        ref.watch(discoverSideProvider) == DiscoverSide.ideas;

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        // Keeps every tab alive, so half-typed text isn't lost.
        body: IndexedStack(
          index: tab.index,
          children: const [
            DiscoverScreen(),
            YourPlansScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ref.watch(saveFailedProvider).isNotEmpty)
              const _SaveFailedBar(),
            HomeBar(
              tab: tab,
              onTab: ref.read(homeTabProvider.notifier).pick,
              profileNeedsName: profile != null && !profile.hasName,
              addLabel: addsIdea ? 'Pop an idea' : 'Start a plan',
              onAdd: addsIdea ? () => popAnIdea(context) : _openForm,
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveFailedBar extends ConsumerWidget {
  const _SaveFailedBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
    decoration: BoxDecoration(
      color: const Color(0xFFFFBBA6),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            "Your last change couldn't be saved on this phone.",
            style: TextStyle(color: ink),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: ink),
          onPressed: () {
            ref.read(hangoutsProvider.notifier).saveAgain();
            ref.read(ideasProvider.notifier).saveAgain();
            ref.read(profileProvider.notifier).saveAgain();
          },
          child: const Text('Try again'),
        ),
      ],
    ),
  );
}
