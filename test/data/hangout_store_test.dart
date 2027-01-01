import 'package:campus_hangouts/data/hangout_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('has nothing to load the first time the app opens', () async {
    expect(await PhoneHangoutStore().load(), isNull);
  });

  test('loads what was saved', () async {
    await PhoneHangoutStore().save([
      hangout(going: [priya, me]),
    ]);

    final loaded = await PhoneHangoutStore().load();

    expect(loaded!.single.title, 'Chai break');
    expect(loaded.single.isGoing(me), isTrue);
  });

  test('treats unreadable data as nothing saved instead of crashing', () async {
    final prefs = SharedPreferencesAsync();
    for (final broken in ['not json', '{"a": 1}', '[{"id": 7}]']) {
      await prefs.setString(PhoneHangoutStore.key, broken);
      expect(await PhoneHangoutStore().load(), isNull, reason: broken);
    }
  });
}
