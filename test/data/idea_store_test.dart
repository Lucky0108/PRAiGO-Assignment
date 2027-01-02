import 'package:campus_hangouts/data/idea_store.dart';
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

  test('loads the ideas that were saved', () async {
    expect(await PhoneIdeaStore().load(), isNull);
    await PhoneIdeaStore().save([
      idea(interested: [priya]),
    ]);
    expect((await PhoneIdeaStore().load())!.single.interested, [priya]);
  });

  test('treats unreadable data as nothing saved', () async {
    await SharedPreferencesAsync().setString(PhoneIdeaStore.key, 'oops');
    expect(await PhoneIdeaStore().load(), isNull);
  });
}
