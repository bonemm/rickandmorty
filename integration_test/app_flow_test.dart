import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rick_and_morty/main.dart' as app;
import 'package:rick_and_morty/ui/character_details/widgets/character_details_screen.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/widgets/character_card.dart';
import 'package:rick_and_morty/ui/theme_mode/widgets/theme_mode_button.dart';

/// Сквозной сценарий ТЗ на реальном API. Запускать на чистой установке приложения:
///
///     flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  var isSurfaceConverted = false;

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (Platform.isAndroid && !isSurfaceConverted) {
      await binding.convertFlutterSurfaceToImage();
      isSurfaceConverted = true;
    }
    await tester.pump(const Duration(milliseconds: 500));
    await binding.takeScreenshot(name);
  }

  Finder navigationItem(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('каталог → поиск → детали → назад → избранное → тёмная тема', (tester) async {
    await app.main();
    await tester.pumpUntilFound(find.byType(CharacterCard));
    await tester.pumpUntilImagesLoaded();
    await screenshot(tester, '01_catalog');

    // Поиск по имени: в API четыре разных персонажа с именем «Beth Smith».
    // Одна Beth Smith есть уже на первой странице каталога, поэтому ждём именно результатов поиска.
    await tester.typeSearch('beth smith');
    final bethCards = find.widgetWithText(CharacterCard, 'Beth Smith');
    await tester.pumpUntilFound(bethCards, count: 2);
    await tester.pumpUntilImagesLoaded();
    await tester.hideKeyboard();

    // Тёзки добавляются в избранное независимо друг от друга.
    for (final index in [0, 1]) {
      await tester.tap(find.descendant(of: bethCards.at(index), matching: find.byTooltip(AppStrings.addToFavorites)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(
      find.descendant(of: bethCards, matching: find.byTooltip(AppStrings.removeFromFavorites)),
      findsNWidgets(2),
    );
    await screenshot(tester, '02_search');

    // Детали и возврат к списку с сохранённым запросом.
    await tester.tap(bethCards.first);
    await tester.pumpUntilFound(find.text(AppStrings.species));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpUntilImagesLoaded();
    expect(find.byType(CharacterDetailsScreen), findsOneWidget);
    await screenshot(tester, '03_details');

    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'beth smith');

    await tester.tap(navigationItem(AppStrings.favoritesTab));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CharacterCard), findsNWidgets(2));
    await screenshot(tester, '04_favorites');

    await tester.tap(find.byType(ThemeModeButton).hitTestable());
    await tester.pump(const Duration(seconds: 1));
    await screenshot(tester, '05_favorites_dark');

    await tester.tap(navigationItem(AppStrings.charactersTab));
    await tester.pump(const Duration(seconds: 1));
    await screenshot(tester, '06_search_dark');

    await tester.tap(find.byType(CharacterCard).first);
    await tester.pumpUntilFound(find.text(AppStrings.species));
    await tester.pump(const Duration(seconds: 1));
    await screenshot(tester, '07_details_dark');
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 1));

    await tester.typeSearch('zzzz');
    await tester.pumpUntilFound(find.text(AppStrings.nothingFound('zzzz')));
    await tester.hideKeyboard();
    await screenshot(tester, '08_nothing_found_dark');
  });
}

extension on WidgetTester {
  /// Вводит запрос как пользователь: сначала тап по полю поиска.
  ///
  /// Сам `enterText` повторно не запрашивает клавиатуру у поля, которое уже вводили раньше,
  /// а после перехода на детали и обратно поле теряет фокус.
  Future<void> typeSearch(String query) async {
    await tap(find.byType(TextField));
    await pump(const Duration(milliseconds: 300));
    await enterText(find.byType(TextField), query);
  }

  /// Прячет клавиатуру: скриншот снимает только Flutter-поверхность, а контент под клавиатурой обрезан.
  Future<void> hideKeyboard() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await pump(const Duration(milliseconds: 600));
  }

  /// Ждёт появления виджета: данные приходят из сети, поэтому `pumpAndSettle` здесь не подходит.
  Future<void> pumpUntilFound(Finder finder, {int count = 1, Duration timeout = const Duration(seconds: 20)}) =>
      _pumpUntil(() => finder.evaluate().length >= count, '$count × $finder', timeout);

  /// Ждёт, пока догрузятся сетевые картинки на экране, — чтобы скриншоты были без плейсхолдеров.
  ///
  /// Это не проверка: если CDN ответит медленно, сценарий продолжится без ошибки.
  Future<void> pumpUntilImagesLoaded({Duration timeout = const Duration(seconds: 15)}) async {
    var loaded = 0;
    var expected = 0;
    final deadline = DateTime.now().add(timeout);
    do {
      await pump(const Duration(milliseconds: 100));
      expected = find.byType(CachedNetworkImage).evaluate().length;
      loaded = widgetList<RawImage>(
        find.descendant(of: find.byType(CachedNetworkImage), matching: find.byType(RawImage)),
      ).where((image) => image.image != null).length;
    } while (loaded < expected && DateTime.now().isBefore(deadline));
    if (loaded < expected) debugPrint('Загружено картинок: $loaded из $expected');
  }

  Future<void> _pumpUntil(bool Function() condition, String description, Duration timeout) async {
    final deadline = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) throw TestFailure('Не дождались: $description');
      await pump(const Duration(milliseconds: 100));
    }
  }
}
