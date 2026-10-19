import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/config/dependencies.dart';
import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/domain/models/characters_page.dart';
import 'package:rick_and_morty/ui/app/app.dart';
import 'package:rick_and_morty/ui/character_details/widgets/character_details_screen.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/widgets/character_card.dart';
import 'package:rick_and_morty/ui/core/widgets/portal_loader.dart';
import 'package:rick_and_morty/utils/result.dart';

import '../../fakes/fake_characters_repository.dart';
import '../../helpers/characters.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  late FakeCharactersRepository repository;
  late AppDependencies dependencies;

  setUp(() async {
    repository = FakeCharactersRepository((request) async => Ok(makePage(request.page, totalPages: 1, perPage: 20)));
    dependencies = await createTestDependencies(charactersRepository: repository);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(App(dependencies: dependencies));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  ScrollPosition catalogScrollPosition(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down).first,
      )
      .position;

  testWidgets('сначала показывает загрузку, затем сетку и конец списка', (tester) async {
    final response = Completer<Result<CharactersPage>>();
    repository.onGetPage = (_) => response.future;

    await tester.pumpWidget(App(dependencies: dependencies));

    expect(find.byType(PortalLoader), findsOneWidget);

    response.complete(Ok(makePage(1, totalPages: 1, perPage: 4)));
    await tester.pumpAndSettle();

    expect(find.byType(CharacterCard), findsNWidgets(4));
    expect(find.text(AppStrings.endOfList), findsOneWidget);
  });

  testWidgets('при ошибке показывает причину и загружает заново по «Повторить»', (tester) async {
    repository.onGetPage = (_) async => const Failure(NetworkException('offline'));
    await pumpApp(tester);

    expect(find.text(AppStrings.loadFailed), findsOneWidget);
    expect(find.text('Нет подключения к интернету'), findsOneWidget);

    repository.onGetPage = (request) async => Ok(makePage(request.page, totalPages: 1));
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(find.byType(CharacterCard), findsNWidgets(2));
  });

  testWidgets('без сети показывает сохранённые данные с плашкой', (tester) async {
    repository.onGetPage = (request) async => Ok(makePage(request.page, totalPages: 1, isFromCache: true));

    await pumpApp(tester);

    expect(find.text(AppStrings.offline), findsOneWidget);
    expect(find.byType(CharacterCard), findsNWidgets(2));
  });

  testWidgets('ошибка догрузки видна в подвале, а «Повторить» дозагружает страницу', (tester) async {
    // Две карточки не заполняют экран, поэтому вторая страница запрашивается сразу — и падает.
    repository.onGetPage = (request) async =>
        request.page == 1 ? Ok(makePage(1, totalPages: 2)) : const Failure(NetworkException('offline'));
    await pumpApp(tester);

    expect(find.textContaining(AppStrings.loadMoreFailed), findsOneWidget);
    expect(find.byType(CharacterCard), findsNWidgets(2));

    repository.onGetPage = (request) async => Ok(makePage(request.page, totalPages: 2));
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(find.byType(CharacterCard), findsNWidgets(4));
    expect(find.text(AppStrings.endOfList), findsOneWidget);
    expect(repository.requests.map((request) => request.page), [1, 2, 2]);
  });

  testWidgets('если по запросу никого нет — сообщает об этом', (tester) async {
    await pumpApp(tester);
    repository.onGetPage = (_) async => const Ok(CharactersPage(characters: [], page: 1, totalPages: 0));

    await search(tester, 'zzzz');

    expect(find.text(AppStrings.nothingFound('zzzz')), findsOneWidget);
    expect(repository.requests.last, (page: 1, name: 'zzzz'));
  });

  testWidgets('после возврата с деталей список, запрос и прокрутка сохраняются без новых запросов', (tester) async {
    await pumpApp(tester);
    await search(tester, 'rick');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    final offset = catalogScrollPosition(tester).pixels;
    final requestsBefore = repository.requests.length;

    await tester.tap(find.byType(CharacterCard).hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.byType(CharacterDetailsScreen), findsOneWidget);

    // pageBack() ищет подсказку «Back», а интерфейс приложения на русском — нажимаем кнопку напрямую.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(CharacterDetailsScreen), findsNothing);
    expect(offset, greaterThan(0));
    expect(catalogScrollPosition(tester).pixels, offset);
    expect(tester.widget<TextField>(find.byType(TextField, skipOffstage: false)).controller!.text, 'rick');
    expect(repository.requests, hasLength(requestsBefore));
  });

  testWidgets('звезда в каталоге добавляет персонажа на вкладку избранного', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip(AppStrings.addToFavorites).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.favoritesTab));
    await tester.pumpAndSettle();

    expect(find.byType(CharacterCard), findsOneWidget);
    expect(find.text('Character 1'), findsOneWidget);
  });
}
