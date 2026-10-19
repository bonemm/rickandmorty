import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/data/models/character_json.dart';
import 'package:rick_and_morty/domain/models/character.dart';

import '../../helpers/characters.dart';

void main() {
  group('charactersResponseFromJson', () {
    test('разбирает реальный ответ API', () {
      final response = charactersResponseFromJson(jsonDecode(readFixture('characters_page_1.json')));

      expect(response.totalPages, 42);
      expect(response.characters, hasLength(8));
      final rick = response.characters.first;
      expect(rick.id, 1);
      expect(rick.name, 'Rick Sanchez');
      expect(rick.status, CharacterStatus.alive);
      expect(rick.gender, CharacterGender.male);
      expect(rick.species, 'Human');
      expect(rick.origin, 'Earth (C-137)');
      expect(rick.location, 'Citadel of Ricks');
      expect(rick.imageUrl, 'https://rickandmortyapi.com/api/character/avatar/1.jpeg');
      expect(rick.episodeCount, 3);
    });

    test('распознаёт все статусы, включая «unknown» в нижнем регистре', () {
      final characters = charactersResponseFromJson(jsonDecode(readFixture('characters_page_1.json'))).characters;
      final statusById = {for (final character in characters) character.id: character.status};

      expect(statusById[1], CharacterStatus.alive);
      expect(statusById[7], CharacterStatus.unknown);
      expect(statusById[8], CharacterStatus.dead);
    });

    test('бросает FormatException на неожиданной структуре', () {
      expect(() => charactersResponseFromJson({'results': <Object?>[]}), throwsFormatException);
      expect(
        () => charactersResponseFromJson({
          'info': {'pages': 1},
          'results': [
            {'id': '1'},
          ],
        }),
        throwsFormatException,
      );
    });
  });

  group('формат хранилища', () {
    test('сохраняет и восстанавливает персонажа без потерь', () {
      final character = makeCharacter(id: 4, name: 'Beth Smith', gender: CharacterGender.female);

      expect(characterFromStorageJson(characterToStorageJson(character)), character);
    });

    test('возвращает null для повреждённой записи', () {
      final json = characterToStorageJson(makeCharacter(id: 1));

      expect(characterFromStorageJson({...json}..remove('name')), isNull);
      expect(characterFromStorageJson({...json, 'status': 'zombie'}), isNull);
      expect(characterFromStorageJson('not a map'), isNull);
    });
  });

  test('равные персонажи имеют равный hashCode', () {
    final a = makeCharacter(id: 1, name: 'Rick');
    final b = makeCharacter(id: 1, name: 'Rick');

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(makeCharacter(id: 2, name: 'Rick')));
  });
}
