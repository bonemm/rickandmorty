import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/config/dependencies.dart';
import 'package:rick_and_morty/config/dependencies_scope.dart';
import 'package:rick_and_morty/data/repositories/characters_repository.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/data/repositories/settings_repository.dart';
import 'package:rick_and_morty/ui/core/themes/app_theme.dart';

import '../fakes/fake_cache_manager.dart';
import 'test_storage.dart';

/// Зависимости приложения с подменённой сетью, хранилищем и кэшем картинок.
Future<AppDependencies> createTestDependencies({
  required CharactersRepository charactersRepository,
  Map<String, Object> storedValues = const {},
}) async {
  final storage = await createTestStorage(storedValues);
  return AppDependencies(
    charactersRepository: charactersRepository,
    favoritesRepository: FavoritesRepository(storage: storage),
    settingsRepository: SettingsRepository(storage: storage),
    imageCacheManager: FakeCacheManager(),
  );
}

extension PumpWithDependencies on WidgetTester {
  /// Отдельный виджет в окружении приложения: DI-скоуп и тема.
  Future<void> pumpWithDependencies(Widget widget, AppDependencies dependencies) => pumpWidget(
    DependenciesScope(
      dependencies: dependencies,
      child: MaterialApp(theme: AppTheme.light, home: widget),
    ),
  );
}
