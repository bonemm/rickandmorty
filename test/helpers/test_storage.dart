import 'package:rick_and_morty/data/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// [LocalStorage] поверх in-memory реализации SharedPreferences: без платформенных каналов.
Future<LocalStorage> createTestStorage([Map<String, Object> values = const {}]) async {
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData(values);
  return LocalStorage(
    await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions()),
  );
}
