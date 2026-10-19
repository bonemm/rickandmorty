import 'package:flutter/material.dart';
import 'package:rick_and_morty/data/repositories/settings_repository.dart';

/// Режим темы. Сохранённое значение читается синхронно ещё до первого кадра — тема не мигает.
class ThemeModeViewModel extends ChangeNotifier {
  ThemeModeViewModel({required SettingsRepository settingsRepository})
    : _settingsRepository = settingsRepository,
      _themeMode = settingsRepository.themeMode;

  final SettingsRepository _settingsRepository;
  ThemeMode _themeMode;

  /// По умолчанию [ThemeMode.system] — пока пользователь не выбрал тему сам.
  ThemeMode get themeMode => _themeMode;

  /// Переключает на противоположную тему относительно той, что видна сейчас.
  Future<void> toggle(Brightness current) async {
    _themeMode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _settingsRepository.setThemeMode(_themeMode);
  }
}
