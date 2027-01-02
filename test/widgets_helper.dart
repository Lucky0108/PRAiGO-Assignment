import 'package:campus_hangouts/app.dart';
import 'package:campus_hangouts/data/sample_campus.dart';
import 'package:campus_hangouts/models/hangout.dart';
import 'package:campus_hangouts/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Opens the whole app on a small phone with [hangouts] already saved.
Future<void> openApp(
  WidgetTester tester,
  List<Hangout> hangouts, {
  DateTime Function()? clock,
  double textScale = 1,
  FakeStore? store,
  FakeProfileStore? profiles,
  FakeIdeaStore? ideas,
  SampleCampus campus = const QuietCampus(),
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hangoutStoreProvider.overrideWithValue(store ?? FakeStore(hangouts)),
        clockProvider.overrideWithValue(clock ?? () => now),
        profileStoreProvider.overrideWithValue(profiles ?? FakeProfileStore()),
        ideaStoreProvider.overrideWithValue(ideas ?? FakeIdeaStore()),
        sampleCampusProvider.overrideWithValue(campus),
      ],
      child: const CampusHangoutsApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls to [target] if needed, taps it and waits for things to settle.
Future<void> tapOn(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      150,
      scrollable: find.byType(Scrollable).first,
    );
  }
  if (Scrollable.maybeOf(tester.element(target)) != null) {
    await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
    await tester.pumpAndSettle();
  }
  await tester.tap(target);
  await tester.pumpAndSettle();
}
