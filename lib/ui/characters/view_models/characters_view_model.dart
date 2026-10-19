import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rick_and_morty/data/repositories/characters_repository.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/domain/models/characters_page.dart';
import 'package:rick_and_morty/utils/result.dart';

enum CharactersStatus { loading, success, empty, failure }

/// Каталог персонажей: первая страница, догрузка, поиск по имени и pull-to-refresh.
///
/// Каждый новый запрос первой страницы (старт, поиск, повтор, обновление) увеличивает [_generation].
/// Ответы, пришедшие для устаревшего поколения, отбрасываются: побеждает последний запрос,
/// а догрузка, начатая до смены запроса, не допишет чужие страницы в новый список.
class CharactersViewModel extends ChangeNotifier {
  CharactersViewModel({
    required this._charactersRepository,
    required this._favoritesRepository,
    this.searchDebounce = const Duration(milliseconds: 400),
  }) {
    _favoritesRepository.addListener(notifyListeners);
  }

  final CharactersRepository _charactersRepository;
  final FavoritesRepository _favoritesRepository;
  final Duration searchDebounce;

  CharactersStatus _status = CharactersStatus.loading;
  List<Character> _characters = const [];
  int _page = 0;
  int _totalPages = 0;
  bool _isFromCache = false;
  Exception? _error;
  bool _isLoadingMore = false;
  Exception? _loadMoreError;
  String _query = '';
  int _generation = 0;
  Timer? _searchTimer;
  bool _isDisposed = false;

  CharactersStatus get status => _status;
  List<Character> get characters => _characters;

  /// Текущий поисковый запрос; пустая строка — весь каталог.
  String get query => _query;
  bool get hasMore => _page < _totalPages;

  /// Последняя загруженная страница взята из кэша — сети нет.
  bool get isFromCache => _isFromCache;

  /// Ошибка загрузки первой страницы (для [CharactersStatus.failure]).
  Exception? get error => _error;
  bool get isLoadingMore => _isLoadingMore;

  /// Ошибка догрузки: список остаётся на экране, в футере — «Повторить».
  Exception? get loadMoreError => _loadMoreError;

  bool isFavorite(int characterId) => _favoritesRepository.isFavorite(characterId);

  Future<void> toggleFavorite(Character character) => _favoritesRepository.toggle(character);

  /// Загружает первую страницу: при старте и по кнопке «Повторить».
  Future<void> load() => _loadFirstPage();

  /// Поиск по мере ввода: запрос уходит после паузы [searchDebounce].
  void search(String text) {
    _searchTimer?.cancel();
    final query = text.trim();
    if (query == _query) return;
    _searchTimer = Timer(searchDebounce, () => _applyQuery(query));
  }

  /// Поиск без задержки — по кнопке на клавиатуре или при очистке поля.
  void submitSearch(String text) {
    _searchTimer?.cancel();
    final query = text.trim();
    if (query == _query && _status != CharactersStatus.failure) return;
    _applyQuery(query);
  }

  Future<void> loadMore() async {
    if (_status != CharactersStatus.success || !hasMore || _isLoadingMore) return;
    final generation = _generation;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    final result = await _charactersRepository.getPage(page: _page + 1, name: _query);
    if (_isDisposed || generation != _generation) return;

    _isLoadingMore = false;
    switch (result) {
      case Ok(value: final page):
        _characters = [..._characters, ...page.characters];
        _page = page.page;
        _totalPages = page.totalPages;
        _isFromCache = page.isFromCache;
      case Failure(:final error):
        // Номер страницы не увеличился — «Повторить» запросит ту же страницу.
        _loadMoreError = error;
    }
    notifyListeners();
  }

  /// Pull-to-refresh: перезагружает первую страницу, не убирая с экрана текущий список.
  ///
  /// Возвращает ошибку, если обновить не удалось, — экран покажет её в SnackBar.
  Future<Exception?> refresh() async {
    _searchTimer?.cancel();
    final generation = ++_generation;
    _isLoadingMore = false;
    _loadMoreError = null;

    final result = await _charactersRepository.getPage(page: 1, name: _query);
    if (_isDisposed || generation != _generation) return null;

    switch (result) {
      case Ok(value: final page):
        _applyFirstPage(page);
        notifyListeners();
        return null;
      case Failure(:final error):
        // Если показывать нечего, ошибка становится состоянием экрана.
        if (_status == CharactersStatus.loading || _status == CharactersStatus.failure) {
          _status = CharactersStatus.failure;
          _error = error;
        }
        notifyListeners();
        return error;
    }
  }

  void _applyQuery(String query) {
    _query = query;
    unawaited(_loadFirstPage());
  }

  Future<void> _loadFirstPage() async {
    final generation = ++_generation;
    _status = CharactersStatus.loading;
    _characters = const [];
    _page = 0;
    _totalPages = 0;
    _isFromCache = false;
    _error = null;
    _isLoadingMore = false;
    _loadMoreError = null;
    notifyListeners();

    final result = await _charactersRepository.getPage(page: 1, name: _query);
    if (_isDisposed || generation != _generation) return;

    switch (result) {
      case Ok(value: final page):
        _applyFirstPage(page);
      case Failure(:final error):
        _status = CharactersStatus.failure;
        _error = error;
    }
    notifyListeners();
  }

  void _applyFirstPage(CharactersPage page) {
    _characters = page.characters;
    _page = page.page;
    _totalPages = page.totalPages;
    _isFromCache = page.isFromCache;
    _error = null;
    _status = page.characters.isEmpty ? CharactersStatus.empty : CharactersStatus.success;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    _favoritesRepository.removeListener(notifyListeners);
    super.dispose();
  }
}
