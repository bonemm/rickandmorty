import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/domain/models/favorites_sort.dart';

/// Все тексты интерфейса в одном месте.
abstract final class AppStrings {
  static const appTitle = 'Rick and Morty';
  static const unknown = 'Неизвестно';

  // Навигация
  static const charactersTab = 'Персонажи';
  static const favoritesTab = 'Избранное';

  // Поиск
  static const searchHint = 'Поиск по имени';
  static const clearSearch = 'Очистить поиск';
  static String nothingFound(String query) => 'Никого не нашли по запросу «$query»';
  static const nothingFoundHint = 'Поиск идёт по части имени на английском: например, «rick» или «smith»';

  // Список
  static const loading = 'Открываем портал…';
  static const endOfList = 'Это все персонажи';
  static const offline = 'Нет сети — показаны сохранённые данные';
  static const refreshFailed = 'Не удалось обновить список';
  static const loadMoreFailed = 'Не удалось загрузить продолжение';
  static const loadFailed = 'Не удалось загрузить персонажей';
  static const retry = 'Повторить';

  /// Понятное пользователю описание ошибки — без технических подробностей.
  static String error(Exception error) => switch (error) {
    NetworkException() => 'Нет подключения к интернету',
    ServerException(:final statusCode) => 'Сервер недоступен (код $statusCode)',
    ParsingException() => 'Сервер прислал неожиданный ответ',
    _ => 'Что-то пошло не так',
  };

  // Избранное
  static const addToFavorites = 'Добавить в избранное';
  static const removeFromFavorites = 'Убрать из избранного';
  static String removedFromFavorites(String name) => 'Убрали из избранного: $name';
  static const undo = 'Отменить';
  static const emptyFavoritesTitle = 'В избранном пока пусто';
  static const emptyFavoritesHint = 'Отмечайте персонажей звёздочкой — они появятся здесь';
  static const sort = 'Сортировка';
  static String sortLabel(FavoritesSort sort) => switch (sort) {
    FavoritesSort.newestFirst => 'Сначала новые',
    FavoritesSort.byName => 'По имени',
    FavoritesSort.byStatus => 'По статусу',
  };

  // Тема
  static const darkTheme = 'Тёмная тема';
  static const lightTheme = 'Светлая тема';

  // Детали персонажа
  static const status = 'Статус';
  static const species = 'Вид';
  static const type = 'Подвид';
  static const gender = 'Пол';
  static const origin = 'Происхождение';
  static const location = 'Последняя локация';
  static const appearances = 'Появления';

  /// Статус с согласованием по роду: «Жива», «Мёртв».
  static String statusLabel(CharacterStatus status, CharacterGender gender) {
    final isFemale = gender == CharacterGender.female;
    return switch (status) {
      CharacterStatus.alive => isFemale ? 'Жива' : 'Жив',
      CharacterStatus.dead => isFemale ? 'Мертва' : 'Мёртв',
      CharacterStatus.unknown => 'Статус неизвестен',
    };
  }

  static String genderLabel(CharacterGender gender) => switch (gender) {
    CharacterGender.female => 'Женский',
    CharacterGender.male => 'Мужской',
    CharacterGender.genderless => 'Бесполый',
    CharacterGender.unknown => unknown,
  };

  /// Перевод вида из API; незнакомые значения показываются как есть.
  static String speciesLabel(String species) => switch (species) {
    'Human' => 'Человек',
    'Alien' => 'Пришелец',
    'Humanoid' => 'Гуманоид',
    'Animal' => 'Животное',
    'Robot' => 'Робот',
    'Mythological Creature' => 'Мифическое существо',
    'Cronenberg' => 'Кроненберг',
    'Disease' => 'Болезнь',
    'unknown' || '' => unknown,
    _ => species,
  };

  /// Название места; API присылает «unknown», если оно неизвестно.
  static String placeLabel(String place) => place == 'unknown' || place.isEmpty ? unknown : place;

  static String episodes(int count) => '$count ${_plural(count, 'эпизод', 'эпизода', 'эпизодов')}';

  static String _plural(int count, String one, String few, String many) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }
}
