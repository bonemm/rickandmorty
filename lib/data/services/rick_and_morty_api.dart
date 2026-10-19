import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:rick_and_morty/data/models/character_json.dart';
import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/utils/result.dart';

/// REST-клиент https://rickandmortyapi.com/documentation.
class RickAndMortyApi {
  RickAndMortyApi({required this._client, this.timeout = const Duration(seconds: 10)});

  static const _host = 'rickandmortyapi.com';

  final http.Client _client;
  final Duration timeout;

  /// Страница персонажей (с 1). [name] — фильтр по подстроке имени без учёта регистра.
  ///
  /// Когда по фильтру ничего не найдено (или страница за пределами списка), API отвечает
  /// `404 {"error": "There is nothing here"}`. Это не ошибка, а пустой результат.
  Future<Result<CharactersResponse>> fetchCharacters({required int page, String name = ''}) async {
    final uri = Uri.https(_host, '/api/character', {'page': '$page', if (name.isNotEmpty) 'name': name});
    try {
      final response = await _client.get(uri).timeout(timeout);
      final body = utf8.decode(response.bodyBytes);
      return switch (response.statusCode) {
        200 => Ok(charactersResponseFromJson(jsonDecode(body))),
        404 when _isNothingHere(body) => const Ok((characters: [], totalPages: 0)),
        final statusCode => _fail(uri, ServerException(statusCode)),
      };
    } on TimeoutException {
      return _fail(uri, const NetworkException('Превышено время ожидания ответа'));
    } on http.ClientException catch (error) {
      return _fail(uri, NetworkException(error.message));
    } on FormatException catch (error) {
      return _fail(uri, ParsingException(error.message));
    }
  }

  static bool _isNothingHere(String body) {
    try {
      return switch (jsonDecode(body)) {
        {'error': String()} => true,
        _ => false,
      };
    } on FormatException {
      return false;
    }
  }

  Failure<CharactersResponse> _fail(Uri uri, ApiException error) {
    log('GET $uri → $error', name: 'RickAndMortyApi');
    return Failure(error);
  }
}
