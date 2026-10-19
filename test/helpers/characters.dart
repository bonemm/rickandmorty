import 'dart:io';

import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/domain/models/characters_page.dart';

Character makeCharacter({
  required int id,
  String? name,
  CharacterStatus status = CharacterStatus.alive,
  CharacterGender gender = CharacterGender.male,
}) => Character(
  id: id,
  name: name ?? 'Character $id',
  status: status,
  species: 'Human',
  type: '',
  gender: gender,
  origin: 'Earth (C-137)',
  location: 'Citadel of Ricks',
  imageUrl: 'https://rickandmortyapi.com/api/character/avatar/$id.jpeg',
  episodeCount: 1,
);

/// Страница [page] из [perPage] персонажей с id, уникальными в пределах всего списка.
CharactersPage makePage(int page, {int totalPages = 3, int perPage = 2, bool isFromCache = false}) => CharactersPage(
  characters: [for (var i = 1; i <= perPage; i++) makeCharacter(id: (page - 1) * perPage + i)],
  page: page,
  totalPages: totalPages,
  isFromCache: isFromCache,
);

/// Реальный ответ API, сокращённый до 8 персонажей (см. test/fixtures).
String readFixture(String name) => File('test/fixtures/$name').readAsStringSync();
