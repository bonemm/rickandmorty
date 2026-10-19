import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/data/repositories/settings_repository.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/domain/models/favorites_sort.dart';
import 'package:rick_and_morty/ui/favorites/view_models/favorites_view_model.dart';

import '../../helpers/characters.dart';
import '../../helpers/test_storage.dart';

void main() {
  late FavoritesRepository favoritesRepository;
  late SettingsRepository settingsRepository;

  final rick = makeCharacter(id: 1, name: 'rick', status: CharacterStatus.dead);
  final bethUnknown = makeCharacter(id: 2, name: 'Beth', status: CharacterStatus.unknown);
  final morty = makeCharacter(id: 3, name: 'Morty');
  final bethAlive = makeCharacter(id: 4, name: 'Beth');

  setUp(() async {
    final storage = await createTestStorage();
    favoritesRepository = FavoritesRepository(storage: storage);
    settingsRepository = SettingsRepository(storage: storage);
    for (final character in [rick, bethUnknown, morty, bethAlive]) {
      await favoritesRepository.add(character);
    }
  });

  FavoritesViewModel createViewModel() {
    final viewModel = FavoritesViewModel(
      favoritesRepository: favoritesRepository,
      settingsRepository: settingsRepository,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  List<int> ids(FavoritesViewModel viewModel) => viewModel.characters.map((character) => character.id).toList();

  test('по умолчанию сначала новые', () {
    expect(ids(createViewModel()), [4, 3, 2, 1]);
  });

  test('по имени — без учёта регистра, тёзки упорядочены по id', () async {
    final viewModel = createViewModel();

    await viewModel.setSort(FavoritesSort.byName);

    expect(ids(viewModel), [2, 4, 3, 1]);
  });

  test('по статусу — живые, мёртвые, затем неизвестные', () async {
    final viewModel = createViewModel();

    await viewModel.setSort(FavoritesSort.byStatus);

    expect(ids(viewModel), [4, 3, 1, 2]);
  });

  test('выбранная сортировка сохраняется между запусками', () async {
    await createViewModel().setSort(FavoritesSort.byStatus);

    expect(createViewModel().sort, FavoritesSort.byStatus);
  });

  test('отмена удаления возвращает персонажа на прежнее место', () async {
    final viewModel = createViewModel();

    final undo = await viewModel.remove(bethUnknown);

    expect(ids(viewModel), [4, 3, 1]);

    undo!();
    await Future<void>.delayed(Duration.zero);

    expect(ids(viewModel), [4, 3, 2, 1]);
    expect(favoritesRepository.favorites, [rick, bethUnknown, morty, bethAlive]);
  });
}
