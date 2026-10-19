import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/data/models/character_json.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/data/services/local_storage.dart';
import 'package:rick_and_morty/domain/models/character.dart';

import '../../helpers/characters.dart';
import '../../helpers/test_storage.dart';

void main() {
  late LocalStorage storage;
  late FavoritesRepository repository;

  setUp(() async {
    storage = await createTestStorage();
    repository = FavoritesRepository(storage: storage);
  });

  test('тёзки с разными id добавляются в избранное независимо', () async {
    // Регрессия: раньше избранное сравнивалось по имени, и звезда у Beth #38 снимала Beth #4.
    final bethFromEarth = makeCharacter(id: 4, name: 'Beth Smith', gender: CharacterGender.female);
    final bethFromC137 = makeCharacter(id: 38, name: 'Beth Smith', gender: CharacterGender.female);

    await repository.toggle(bethFromEarth);
    await repository.toggle(bethFromC137);

    expect(repository.isFavorite(4), isTrue);
    expect(repository.isFavorite(38), isTrue);
    expect(repository.favorites, [bethFromEarth, bethFromC137]);

    await repository.toggle(bethFromC137);

    expect(repository.isFavorite(4), isTrue);
    expect(repository.isFavorite(38), isFalse);
  });

  test('сохраняет избранное между запусками в порядке добавления', () async {
    await repository.add(makeCharacter(id: 2));
    await repository.add(makeCharacter(id: 1));

    final restored = FavoritesRepository(storage: storage);

    expect(restored.favorites.map((character) => character.id), [2, 1]);
  });

  test('отмена удаления возвращает персонажа на прежнее место', () async {
    for (final id in [1, 2, 3]) {
      await repository.add(makeCharacter(id: id));
    }

    final index = await repository.remove(2);
    await repository.add(makeCharacter(id: 2), index: index);

    expect(index, 1);
    expect(repository.favorites.map((character) => character.id), [1, 2, 3]);
  });

  test('уведомляет слушателей об изменениях', () async {
    var notifications = 0;
    repository.addListener(() => notifications++);

    await repository.toggle(makeCharacter(id: 1));
    await repository.toggle(makeCharacter(id: 1));

    expect(notifications, 2);
  });

  test('пропускает повреждённые записи и не падает на битом JSON', () async {
    final valid = makeCharacter(id: 7);
    final partlyBroken = await createTestStorage({
      'favorites.v1': '[{"id": 1}, ${jsonEncode(characterToStorageJson(valid))}]',
    });
    final fullyBroken = await createTestStorage({'favorites.v1': 'not json'});

    expect(FavoritesRepository(storage: partlyBroken).favorites, [valid]);
    expect(FavoritesRepository(storage: fullyBroken).favorites, isEmpty);
  });
}
