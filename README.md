<div align="center">

<img src="assets/branding/icon.png" width="96" alt="Иконка приложения">

# Rick and Morty — каталог персонажей

Flutter-приложение для просмотра и поиска персонажей вселенной «Рика и Морти»<br>
на данных открытого [Rick and Morty API](https://rickandmortyapi.com/documentation). Выполнено как тестовое задание.

[![CI](https://github.com/bonemm/rickandmorty/actions/workflows/ci.yml/badge.svg)](https://github.com/bonemm/rickandmorty/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-8A2BE2)

| Каталог | Поиск | Детали | Избранное |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/catalog.png" width="200" alt="Каталог"> | <img src="docs/screenshots/search.png" width="200" alt="Поиск"> | <img src="docs/screenshots/details.png" width="200" alt="Детали"> | <img src="docs/screenshots/favorites_dark.png" width="200" alt="Избранное в тёмной теме"> |

<img src="docs/demo.gif" width="260" alt="Демо: каталог, поиск, детали, избранное и тёмная тема">

</div>

## Соответствие ТЗ

| Требование | Как реализовано |
|---|---|
| Список персонажей: изображение, имя, статус | Адаптивная сетка карточек: число колонок зависит от ширины экрана. Статус — цветная точка и подпись |
| Постраничная загрузка при прокрутке | Следующая страница запрашивается заранее, за ~600 px до конца списка. Параллельных запросов нет. После последней из 42 страниц — «Это все персонажи» |
| Поиск по имени | Запрос уходит через 400 мс после ввода. Внутри результатов тоже работает пагинация. Ответы на устаревшие запросы отбрасываются |
| Состояния загрузки, ошибки и отсутствия результатов | Экран загрузки. Ошибка с понятной причиной и кнопкой «Повторить». «Никого не нашли по запросу…». Ошибка догрузки показывается в подвале списка, уже загруженное не пропадает |
| Экран деталей: имя, изображение, статус, вид, происхождение, текущая локация | Всё перечисленное, плюс пол, подвид и число эпизодов. Hero-анимация картинки |
| Возврат к списку с сохранением состояния | Детали открываются поверх списка: позиция прокрутки, поисковый запрос и загруженные страницы сохраняются. Покрыто виджет-тестом |
| REST API | Собственный клиент на `http`: таймаут, типизированные ошибки |

### Сверх ТЗ

- **Избранное.** Добавление звёздочкой с анимацией, счётчик на вкладке. Три сортировки (сначала новые / по имени / по статусу), выбор запоминается. Удаление с кнопкой «Отменить».
- **Офлайн-режим.** Загруженные страницы и картинки кэшируются. Без сети каталог открывается с плашкой «Нет сети — показаны сохранённые данные».
- **Pull-to-refresh.**
- **Светлая и тёмная тема.** Material 3, палитра построена от цвета портала. По умолчанию тема системная, тема не мигает при запуске.
- **Русская локализация.** Включая согласование статуса с полом персонажа («Жив» / «Жива») и системные тексты Material.
- **Иконка и нативный сплэш**, плавный переход из сплэша в приложение.

## Быстрый старт

Нужен Flutter 3.44 или новее (проверено на 3.44.2, Dart 3.12). Для iOS CocoaPods не требуется: плагины подключаются через Swift Package Manager.

```bash
git clone https://github.com/bonemm/rickandmorty.git
cd rickandmorty
flutter pub get
flutter run
```

Готовый APK лежит в артефактах [CI](https://github.com/bonemm/rickandmorty/actions/workflows/ci.yml). При пуше тега `v*` его автоматически публикует workflow [Release](.github/workflows/release.yml).

## Архитектура

MVVM по [официальному гайду Flutter](https://docs.flutter.dev/app-architecture). Сторонних библиотек управления состоянием нет: только `ChangeNotifier`, `ListenableBuilder` и `InheritedWidget`.

```mermaid
flowchart LR
    subgraph UI
        Screens[Экраны] --> VM[ViewModel<br/>ChangeNotifier]
    end
    subgraph Data
        VM --> CR[CharactersRepository]
        VM --> FR[FavoritesRepository]
        VM --> SR[SettingsRepository]
        CR --> API[RickAndMortyApi<br/>http]
        CR --> LS[LocalStorage<br/>SharedPreferences]
        FR --> LS
        SR --> LS
    end
```

**Ключевые решения**

- **Единый источник правды.** Избранное живёт только в `FavoritesRepository`, все экраны подписаны на него. Звезда в каталоге, в деталях и на вкладке избранного всегда синхронна. Персонажей сравниваем по `id`: в API 46 имён носят 115 разных персонажей. Например, Beth Smith — это четыре разных персонажа.
- **Ошибки — это значения.** Сервисы и репозитории возвращают `Result<T>` (`Ok` / `Failure`). Ошибки API типизированы: `NetworkException`, `ServerException`, `ParsingException`. Пользователь видит понятный текст, а не стектрейс.
- **Гонки запросов.** Каждый новый запрос первой страницы (поиск, повтор, обновление) получает своё «поколение». Устаревшие ответы отбрасываются, а догрузка, начатая до смены запроса, не допишет чужие страницы в новый список.
- **Старт без гонок.** Хранилище загружается до `runApp`, пока на экране нативный сплэш. Репозитории читают данные синхронно, тема применяется с первого кадра.
- **Особенность API.** Пустой результат поиска приходит как `404 {"error": "There is nothing here"}`, в том числе для запросов кириллицей. Клиент трактует такой ответ как пустой список, а не как ошибку.

**Почему так**

- **Без BLoC/Riverpod.** На два экрана с одним общим состоянием встроенных средств Flutter хватает. ViewModel не зависят от виджетов, поэтому перейти на любую библиотеку можно, не трогая слой данных.
- **SharedPreferences для кэша.** Данных немного: 826 персонажей — примерно 300 КБ. Кэш постраничный, каждая страница лежит под своим ключом, поэтому запись затрагивает только одну страницу. Если данных станет больше, разумно перейти на SQLite (drift). Изменится только `CharactersRepository`.

## Структура проекта

```
lib/
├── main.dart                 # загрузка зависимостей до первого кадра, runApp
├── config/                   # composition root (AppDependencies) и DI-скоуп
├── data/
│   ├── models/               # разбор JSON из API и формат локального хранилища
│   ├── services/             # RickAndMortyApi (http), LocalStorage (SharedPreferences)
│   └── repositories/         # персонажи (сеть + кэш), избранное, настройки
├── domain/models/            # Character, CharactersPage, FavoritesSort
├── ui/
│   ├── app/                  # MaterialApp, нижняя навигация
│   ├── characters/           # каталог: поиск, пагинация, состояния экрана
│   ├── character_details/    # экран деталей
│   ├── favorites/            # избранное: сортировка, отмена удаления
│   ├── theme_mode/           # переключение темы
│   └── core/                 # тема, тексты, общие виджеты
└── utils/result.dart         # Result<T>: Ok / Failure
```

## Стек

| Пакет | Версия | Зачем |
|---|---|---|
| Flutter / Dart | 3.44.2 / 3.12 | — |
| [http](https://pub.dev/packages/http) | 1.6.0 | REST-запросы |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | 2.5.4 | кэш страниц, избранное, настройки |
| [cached_network_image](https://pub.dev/packages/cached_network_image) + [flutter_cache_manager](https://pub.dev/packages/flutter_cache_manager) | 3.4.1 | дисковый кэш картинок для офлайн-режима |
| flutter_localizations | SDK | системные тексты Material на русском |

Для разработки: `flutter_lints` плюс строгие правила анализатора (`strict-casts`, `strict-inference`, `strict-raw-types`), `fake_async`, `shared_preferences_platform_interface` (in-memory хранилище в тестах), `integration_test`, `flutter_launcher_icons`, `flutter_native_splash`.

## Тесты

```bash
flutter test                  # 61 unit- и widget-тест
flutter test --coverage       # то же + отчёт coverage/lcov.info (покрытие lib/ — около 90 % строк)

# сквозной сценарий на реальном API (симулятор или устройство), сохраняет скриншоты в build/screenshots
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart
```

Что покрыто:

- **Разбор ответа API** на реальной фикстуре; ошибки сети, сервера, таймаута и битого JSON; `404 «There is nothing here»` → пустой результат.
- **Кэш и офлайн.** Без сети отдаётся сохранённая страница. Результаты поиска не кэшируются. Повреждённые данные не роняют приложение.
- **Избранное.** Тёзки с разными `id` добавляются независимо — регрессия исходного бага. Порядок и «Отменить» сохраняются.
- **ViewModel каталога.** Пагинация и её конец. Один запрос при параллельных вызовах. Повтор той же страницы после ошибки. Дебаунс поиска (на `fake_async`). Устаревшие ответы отбрасываются.
- **Виджеты.** Карточка, экран деталей, все состояния каталога. Сценарий «детали → назад»: позиция прокрутки, запрос и отсутствие повторных запросов.

Без mock-библиотек: фейки через `implements`, `MockClient` из пакета `http`, in-memory SharedPreferences. CI на каждый push проверяет форматирование, `flutter analyze --fatal-infos` и тесты, а затем собирает APK.

## Что можно улучшить

- Поиск по закэшированным персонажам без сети. Сейчас поиск работает только онлайн, офлайн доступен каталог.
- Фильтры API: статус, вид, пол.
- Golden-тесты карточки и экранов.
- drift вместо SharedPreferences, если объём данных вырастет.

## Данные и права

Данные — [The Rick and Morty API](https://rickandmortyapi.com). «Rick and Morty» — товарный знак Adult Swim. Проект некоммерческий, сделан в рамках тестового задания.
