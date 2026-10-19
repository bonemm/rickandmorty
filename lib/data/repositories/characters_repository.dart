import 'dart:async';
import 'dart:developer';

import 'package:rick_and_morty/data/models/character_json.dart';
import 'package:rick_and_morty/data/services/local_storage.dart';
import 'package:rick_and_morty/data/services/rick_and_morty_api.dart';
import 'package:rick_and_morty/domain/models/characters_page.dart';
import 'package:rick_and_morty/utils/result.dart';

/// Персонажи: сеть — основной источник, локальный кэш — запасной.
///
/// Кэшируется только список без фильтра и постранично: каждая страница лежит под своим ключом
/// вместе с общим числом страниц, так что запись одной страницы не переписывает весь список.
class CharactersRepository {
  CharactersRepository({required this._api, required this._storage});

  final RickAndMortyApi _api;
  final LocalStorage _storage;

  static String _pageKey(int page) => 'characters.v1.page.$page';

  /// Страница [page] (с 1). [name] — поиск по имени; пустая строка — весь список.
  Future<Result<CharactersPage>> getPage({required int page, String name = ''}) async {
    assert(page >= 1, 'Страницы нумеруются с 1');
    final query = name.trim();
    final result = await _api.fetchCharacters(page: page, name: query);
    switch (result) {
      case Ok(value: final response):
        final charactersPage = CharactersPage(
          characters: response.characters,
          page: page,
          totalPages: response.totalPages,
        );
        if (query.isEmpty) unawaited(_savePage(charactersPage));
        return Ok(charactersPage);
      case Failure(:final error):
        // Свежие данные получить не удалось — отдаём сохранённую страницу, если она есть.
        final cached = query.isEmpty ? _readPage(page) : null;
        return cached != null ? Ok(cached) : Failure(error);
    }
  }

  CharactersPage? _readPage(int page) {
    if (_storage.readJson(_pageKey(page)) case {
      'totalPages': final int totalPages,
      'characters': final List<Object?> items,
    }) {
      final characters = items.map(characterFromStorageJson).nonNulls.toList();
      // Повреждённая страница считается промахом кэша.
      if (characters.length != items.length) return null;
      return CharactersPage(characters: characters, page: page, totalPages: totalPages, isFromCache: true);
    }
    return null;
  }

  Future<void> _savePage(CharactersPage page) async {
    try {
      await _storage.writeJson(_pageKey(page.page), {
        'totalPages': page.totalPages,
        'characters': [for (final character in page.characters) characterToStorageJson(character)],
      });
    } on Exception catch (error) {
      log('Не удалось сохранить страницу ${page.page}: $error', name: 'CharactersRepository');
    }
  }
}
