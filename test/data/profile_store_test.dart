import 'package:campus_hangouts/data/profile_store.dart';
import 'package:campus_hangouts/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('loads the profile that was saved', () async {
    expect(await PhoneProfileStore().load(), isNull);
    await PhoneProfileStore().save(const Profile(name: 'Lakshay', age: 21));
    final loaded = await PhoneProfileStore().load();
    expect(loaded!.name, 'Lakshay');
    expect(loaded.age, 21);
  });

  test('treats unreadable data as no profile', () async {
    await SharedPreferencesAsync().setString(PhoneProfileStore.key, 'oops');
    expect(await PhoneProfileStore().load(), isNull);
  });
}
