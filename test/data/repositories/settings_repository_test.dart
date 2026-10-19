import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/data/repositories/settings_repository.dart';
import 'package:rick_and_morty/domain/models/favorites_sort.dart';
import 'package:rick_and_morty/ui/theme_mode/view_models/theme_mode_view_model.dart';

import '../../helpers/test_storage.dart';

void main() {
  test('по умолчанию — системная тема и сначала новые', () async {
    final settings = SettingsRepository(storage: await createTestStorage());

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.favoritesSort, FavoritesSort.newestFirst);
  });

  test('неизвестное сохранённое значение заменяется значением по умолчанию', () async {
    final settings = SettingsRepository(
      storage: await createTestStorage({'settings.themeMode': 'sepia', 'settings.favoritesSort': 'random'}),
    );

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.favoritesSort, FavoritesSort.newestFirst);
  });

  test('переключение темы запоминается и доступно сразу при следующем запуске', () async {
    final storage = await createTestStorage();
    final viewModel = ThemeModeViewModel(settingsRepository: SettingsRepository(storage: storage));
    addTearDown(viewModel.dispose);

    await viewModel.toggle(Brightness.light);

    expect(viewModel.themeMode, ThemeMode.dark);
    expect(SettingsRepository(storage: storage).themeMode, ThemeMode.dark);
  });
}
