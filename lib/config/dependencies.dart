import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import 'package:rick_and_morty/data/repositories/characters_repository.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/data/repositories/settings_repository.dart';
import 'package:rick_and_morty/data/services/local_storage.dart';
import 'package:rick_and_morty/data/services/rick_and_morty_api.dart';

/// Composition root: создаёт сервисы и репозитории и владеет их жизненным циклом.
///
/// В тестах конструктор принимает подменённые зависимости.
class AppDependencies {
  AppDependencies({
    required this.charactersRepository,
    required this.favoritesRepository,
    required this.settingsRepository,
    required this.imageCacheManager,
    this._httpClient,
  });

  /// Готовит зависимости до первого кадра: хранилище загружается целиком,
  /// поэтому дальше всё читается синхронно и без гонок инициализации.
  static Future<AppDependencies> create() async {
    final httpClient = http.Client();
    final storage = await LocalStorage.create();
    return AppDependencies(
      httpClient: httpClient,
      charactersRepository: CharactersRepository(
        api: RickAndMortyApi(client: httpClient),
        storage: storage,
      ),
      favoritesRepository: FavoritesRepository(storage: storage),
      settingsRepository: SettingsRepository(storage: storage),
      // По умолчанию кэш хранит 200 картинок — для офлайн-режима этого мало (персонажей 826).
      imageCacheManager: CacheManager(Config('character_images', maxNrOfCacheObjects: 1000)),
    );
  }

  final http.Client? _httpClient;
  final CharactersRepository charactersRepository;
  final FavoritesRepository favoritesRepository;
  final SettingsRepository settingsRepository;
  final BaseCacheManager imageCacheManager;

  void dispose() {
    favoritesRepository.dispose();
    _httpClient?.close();
  }
}
