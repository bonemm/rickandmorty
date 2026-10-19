import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/data/services/rick_and_morty_api.dart';

import '../../helpers/characters.dart';
import '../../helpers/result_extensions.dart';

void main() {
  RickAndMortyApi apiReturning(int statusCode, String body, {List<Uri>? requests}) => RickAndMortyApi(
    client: MockClient((request) async {
      requests?.add(request.url);
      return http.Response(body, statusCode, headers: {'content-type': 'application/json; charset=utf-8'});
    }),
  );

  test('запрашивает страницу и разбирает ответ', () async {
    final requests = <Uri>[];
    final api = apiReturning(200, readFixture('characters_page_1.json'), requests: requests);

    final result = await api.fetchCharacters(page: 1);

    final response = result.okValue;
    expect(response.characters, hasLength(8));
    expect(response.totalPages, 42);
    expect(requests.single.toString(), 'https://rickandmortyapi.com/api/character?page=1');
  });

  test('передаёт поисковый запрос параметром name', () async {
    final requests = <Uri>[];
    final api = apiReturning(200, readFixture('characters_page_1.json'), requests: requests);

    await api.fetchCharacters(page: 2, name: 'mr. poopy');

    expect(requests.single.queryParameters, {'page': '2', 'name': 'mr. poopy'});
  });

  test('404 «There is nothing here» — это пустой результат, а не ошибка', () async {
    final api = apiReturning(404, '{"error":"There is nothing here"}');

    final result = await api.fetchCharacters(page: 1, name: 'рик');

    final response = result.okValue;
    expect(response.characters, isEmpty);
    expect(response.totalPages, 0);
  });

  test('другой 404 и 5xx — ошибка сервера с кодом', () async {
    final notFound = await apiReturning(404, '<html>Not Found</html>').fetchCharacters(page: 1);
    final serverError = await apiReturning(500, '').fetchCharacters(page: 1);

    expect(notFound.failureError, isA<ServerException>().having((e) => e.statusCode, 'statusCode', 404));
    expect(serverError.failureError, isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500));
  });

  test('битый JSON и неожиданная структура — ошибка разбора', () async {
    final invalidJson = await apiReturning(200, '{oops').fetchCharacters(page: 1);
    final wrongShape = await apiReturning(200, '{"results": 42}').fetchCharacters(page: 1);

    expect(invalidJson.failureError, isA<ParsingException>());
    expect(wrongShape.failureError, isA<ParsingException>());
  });

  test('нет сети — сетевая ошибка', () async {
    final api = RickAndMortyApi(client: MockClient((_) => throw http.ClientException('Connection refused')));

    final result = await api.fetchCharacters(page: 1);

    expect(result.failureError, isA<NetworkException>());
  });

  test('долгий ответ прерывается по таймауту', () async {
    final api = RickAndMortyApi(
      client: MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 10),
    );

    final result = await api.fetchCharacters(page: 1);

    expect(result.failureError, isA<NetworkException>());
  });
}
