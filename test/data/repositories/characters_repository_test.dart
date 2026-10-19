import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rick_and_morty/data/repositories/characters_repository.dart';
import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/data/services/rick_and_morty_api.dart';
import 'package:rick_and_morty/domain/models/characters_page.dart';
import 'package:rick_and_morty/utils/result.dart';

import '../../helpers/characters.dart';
import '../../helpers/result_extensions.dart';
import '../../helpers/test_storage.dart';

void main() {
  late bool isOnline;
  late List<Uri> requests;

  Future<CharactersRepository> createRepository([Map<String, Object> storedValues = const {}]) async {
    final client = MockClient((request) async {
      requests.add(request.url);
      if (!isOnline) throw http.ClientException('No internet');
      return http.Response(readFixture('characters_page_1.json'), 200);
    });
    return CharactersRepository(
      api: RickAndMortyApi(client: client),
      storage: await createTestStorage(storedValues),
    );
  }

  setUp(() {
    isOnline = true;
    requests = [];
  });

  test('отдаёт свежую страницу из сети', () async {
    final repository = await createRepository();

    final page = (await repository.getPage(page: 1)).okValue;

    expect(page.characters, hasLength(8));
    expect(page.isFromCache, isFalse);
    expect(page.hasNext, isTrue);
  });

  test('без сети отдаёт ранее сохранённую страницу', () async {
    final repository = await createRepository();
    await repository.getPage(page: 1);
    isOnline = false;

    final page = (await repository.getPage(page: 1)).okValue;

    expect(page.characters, hasLength(8));
    expect(page.isFromCache, isTrue);
    expect(page.totalPages, 42);
  });

  test('без сети и без кэша возвращает сетевую ошибку', () async {
    final repository = await createRepository();
    isOnline = false;

    final result = await repository.getPage(page: 1);

    expect(result.failureError, isA<NetworkException>());
  });

  test('результаты поиска не кэшируются', () async {
    final repository = await createRepository();
    await repository.getPage(page: 1, name: 'rick');
    isOnline = false;

    final result = await repository.getPage(page: 1, name: 'rick');

    expect(result, isA<Failure<CharactersPage>>());
  });

  test('повреждённая страница в кэше считается промахом', () async {
    final repository = await createRepository({'characters.v1.page.1': '{"totalPages": 42, "characters": [{}]}'});
    isOnline = false;

    final result = await repository.getPage(page: 1);

    expect(result, isA<Failure<CharactersPage>>());
  });

  test('обрезает пробелы в поисковом запросе', () async {
    final repository = await createRepository();

    await repository.getPage(page: 1, name: '  rick ');

    expect(requests.single.queryParameters['name'], 'rick');
  });
}
