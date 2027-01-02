import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HomeTab { discover, yours, profile }

/// The two halves of Discover. Plans have a time and a place. Ideas don't yet.
enum DiscoverSide { plans, ideas }

/// Which tab is open. It lives here because other screens can switch tabs,
/// such as the form, which shows you the plan you've just posted.
final homeTabProvider = NotifierProvider<Choice<HomeTab>, HomeTab>(
  () => Choice(HomeTab.discover),
);

final discoverSideProvider =
    NotifierProvider<Choice<DiscoverSide>, DiscoverSide>(
      () => Choice(DiscoverSide.plans),
    );

class Choice<T> extends Notifier<T> {
  Choice(this._first);

  final T _first;

  @override
  T build() => _first;

  void pick(T value) => state = value;
}
