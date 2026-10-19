import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/domain/models/characters_page.dart';
import 'package:rick_and_morty/ui/characters/view_models/characters_view_model.dart';
import 'package:rick_and_morty/utils/result.dart';

import '../../fakes/fake_characters_repository.dart';
import '../../helpers/characters.dart';
import '../../helpers/test_storage.dart';

void main() {
  late FakeCharactersRepository repository;
  late CharactersViewModel viewModel;

  Future<Result<CharactersPage>> pagesOfThree(PageRequest request) async => Ok(makePage(request.page));
  Future<Result<CharactersPage>> offline(PageRequest request) async => const Failure(NetworkException('offline'));
  List<int> loadedIds() => viewModel.characters.map((character) => character.id).toList();
  List<int> requestedPages() => repository.requests.map((request) => request.page).toList();

  setUp(() async {
    repository = FakeCharactersRepository(pagesOfThree);
    viewModel = CharactersViewModel(
      charactersRepository: repository,
      favoritesRepository: FavoritesRepository(storage: await createTestStorage()),
    );
  });

  tearDown(() => viewModel.dispose());

  group('первая страница', () {
    test('загружается и показывает персонажей', () async {
      await viewModel.load();

      expect(viewModel.status, CharactersStatus.success);
      expect(loadedIds(), [1, 2]);
      expect(viewModel.hasMore, isTrue);
      expect(repository.requests, [(page: 1, name: '')]);
    });

    test('пустой ответ — состояние «ничего не найдено»', () async {
      repository.onGetPage = (_) async => const Ok(CharactersPage(characters: [], page: 1, totalPages: 0));

      await viewModel.load();

      expect(viewModel.status, CharactersStatus.empty);
    });

    test('ошибка показывается, а «Повторить» загружает заново', () async {
      repository.onGetPage = offline;
      await viewModel.load();

      expect(viewModel.status, CharactersStatus.failure);
      expect(viewModel.error, isA<NetworkException>());

      repository.onGetPage = pagesOfThree;
      await viewModel.load();

      expect(viewModel.status, CharactersStatus.success);
      expect(viewModel.error, isNull);
    });

    test('сообщает, что данные взяты из кэша', () async {
      repository.onGetPage = (request) async => Ok(makePage(request.page, isFromCache: true));

      await viewModel.load();

      expect(viewModel.isFromCache, isTrue);
    });
  });

  group('догрузка', () {
    test('дописывает страницы и останавливается на последней', () async {
      await viewModel.load();
      await viewModel.loadMore();
      await viewModel.loadMore();
      await viewModel.loadMore();

      expect(loadedIds(), [1, 2, 3, 4, 5, 6]);
      expect(viewModel.hasMore, isFalse);
      expect(requestedPages(), [1, 2, 3]);
    });

    test('параллельные вызовы отправляют один запрос', () async {
      await viewModel.load();
      final response = Completer<Result<CharactersPage>>();
      repository.onGetPage = (_) => response.future;

      final first = viewModel.loadMore();
      final second = viewModel.loadMore();
      expect(viewModel.isLoadingMore, isTrue);
      response.complete(Ok(makePage(2)));
      await Future.wait([first, second]);

      expect(requestedPages(), [1, 2]);
      expect(loadedIds(), [1, 2, 3, 4]);
    });

    test('после ошибки повторяется та же страница, а список остаётся на экране', () async {
      await viewModel.load();
      repository.onGetPage = offline;
      await viewModel.loadMore();

      expect(viewModel.loadMoreError, isA<NetworkException>());
      expect(loadedIds(), [1, 2]);

      repository.onGetPage = pagesOfThree;
      await viewModel.loadMore();

      expect(requestedPages(), [1, 2, 2]);
      expect(viewModel.loadMoreError, isNull);
      expect(loadedIds(), [1, 2, 3, 4]);
    });

    test('ответ, пришедший после смены запроса, не попадает в новый список', () async {
      await viewModel.load();
      final staleResponse = Completer<Result<CharactersPage>>();
      repository.onGetPage = (_) => staleResponse.future;
      final loadMore = viewModel.loadMore();

      repository.onGetPage = (_) async =>
          Ok(CharactersPage(characters: [makeCharacter(id: 100, name: 'Rick')], page: 1, totalPages: 1));
      viewModel.submitSearch('rick');
      await Future<void>.delayed(Duration.zero);
      staleResponse.complete(Ok(makePage(2)));
      await loadMore;

      expect(loadedIds(), [100]);
    });
  });

  group('поиск', () {
    test('запрос уходит после паузы в наборе', () {
      fakeAsync((async) {
        viewModel.search('r');
        async.elapse(const Duration(milliseconds: 200));
        viewModel.search('ri');
        async.elapse(const Duration(milliseconds: 200));
        viewModel.search('rick ');
        async.elapse(const Duration(milliseconds: 399));

        expect(repository.requests, isEmpty);

        async.elapse(const Duration(milliseconds: 1));

        expect(repository.requests, [(page: 1, name: 'rick')]);
        expect(viewModel.query, 'rick');
      });
    });

    test('ответ на устаревший запрос не перезаписывает результат нового', () async {
      final responses = <String, Completer<Result<CharactersPage>>>{};
      repository.onGetPage = (request) => (responses[request.name] = Completer()).future;

      viewModel.submitSearch('rick');
      viewModel.submitSearch('morty');
      responses['morty']!.complete(
        Ok(CharactersPage(characters: [makeCharacter(id: 2, name: 'Morty Smith')], page: 1, totalPages: 1)),
      );
      await Future<void>.delayed(Duration.zero);
      responses['rick']!.complete(
        Ok(CharactersPage(characters: [makeCharacter(id: 1, name: 'Rick Sanchez')], page: 1, totalPages: 1)),
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.query, 'morty');
      expect(viewModel.characters.single.name, 'Morty Smith');
    });

    test('догрузка внутри результатов поиска передаёт запрос', () async {
      viewModel.submitSearch('rick');
      await Future<void>.delayed(Duration.zero);
      await viewModel.loadMore();

      expect(repository.requests, [(page: 1, name: 'rick'), (page: 2, name: 'rick')]);
    });
  });

  group('pull-to-refresh', () {
    test('при ошибке оставляет список и возвращает ошибку', () async {
      await viewModel.load();
      repository.onGetPage = offline;

      final error = await viewModel.refresh();

      expect(error, isA<NetworkException>());
      expect(viewModel.status, CharactersStatus.success);
      expect(loadedIds(), [1, 2]);
    });

    test('при успехе заменяет список первой страницей', () async {
      await viewModel.load();
      await viewModel.loadMore();

      final error = await viewModel.refresh();

      expect(error, isNull);
      expect(loadedIds(), [1, 2]);
      expect(viewModel.hasMore, isTrue);
    });
  });

  test('отражает изменения избранного', () async {
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    await viewModel.toggleFavorite(makeCharacter(id: 1));

    expect(viewModel.isFavorite(1), isTrue);
    expect(notifications, 1);
  });
}
