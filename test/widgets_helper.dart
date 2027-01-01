import 'package:campus_hangouts/app.dart';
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
}) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hangoutStoreProvider.overrideWithValue(FakeStore(hangouts)),
        clockProvider.overrideWithValue(clock ?? () => now),
        currentStudentProvider.overrideWithValue(me),
      ],
      child: const CampusHangoutsApp(),
    ),
  );
  await tester.pumpAndSettle();
}
