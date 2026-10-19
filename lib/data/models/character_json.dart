import 'package:rick_and_morty/domain/models/character.dart';

/// Ответ `GET /character`: персонажи страницы и общее число страниц.
typedef CharactersResponse = ({List<Character> characters, int totalPages});

/// Разбирает страницу ответа API. Бросает [FormatException], если структура неожиданная.
CharactersResponse charactersResponseFromJson(Object? json) => switch (json) {
  {'info': {'pages': final int pages}, 'results': final List<Object?> results} => (
    characters: [for (final item in results) characterFromApiJson(item)],
    totalPages: pages,
  ),
  _ => throw const FormatException('Неожиданная структура страницы персонажей'),
};

/// Разбирает персонажа в формате API. Бросает [FormatException], если структура неожиданная.
Character characterFromApiJson(Object? json) => switch (json) {
  {
    'id': final int id,
    'name': final String name,
    'status': final String status,
    'species': final String species,
    'type': final String type,
    'gender': final String gender,
    'origin': {'name': final String origin},
    'location': {'name': final String location},
    'image': final String imageUrl,
    'episode': final List<Object?> episodes,
  } =>
    Character(
      id: id,
      name: name,
      status: _parseStatus(status),
      species: species,
      type: type,
      gender: _parseGender(gender),
      origin: origin,
      location: location,
      imageUrl: imageUrl,
      episodeCount: episodes.length,
    ),
  _ => throw FormatException('Неожиданная структура персонажа', json),
};

/// Компактный формат для локального хранилища (кэш страниц и избранное).
Map<String, Object?> characterToStorageJson(Character character) => {
  'id': character.id,
  'name': character.name,
  'status': character.status.name,
  'species': character.species,
  'type': character.type,
  'gender': character.gender.name,
  'origin': character.origin,
  'location': character.location,
  'image': character.imageUrl,
  'episodes': character.episodeCount,
};

/// Обратное преобразование для [characterToStorageJson]. `null`, если запись повреждена.
Character? characterFromStorageJson(Object? json) {
  if (json case {
    'id': final int id,
    'name': final String name,
    'status': final String rawStatus,
    'species': final String species,
    'type': final String type,
    'gender': final String rawGender,
    'origin': final String origin,
    'location': final String location,
    'image': final String imageUrl,
    'episodes': final int episodeCount,
  }) {
    final status = CharacterStatus.values.asNameMap()[rawStatus];
    final gender = CharacterGender.values.asNameMap()[rawGender];
    if (status == null || gender == null) return null;
    return Character(
      id: id,
      name: name,
      status: status,
      species: species,
      type: type,
      gender: gender,
      origin: origin,
      location: location,
      imageUrl: imageUrl,
      episodeCount: episodeCount,
    );
  }
  return null;
}

CharacterStatus _parseStatus(String raw) => switch (raw.toLowerCase()) {
  'alive' => CharacterStatus.alive,
  'dead' => CharacterStatus.dead,
  _ => CharacterStatus.unknown,
};

CharacterGender _parseGender(String raw) => switch (raw.toLowerCase()) {
  'female' => CharacterGender.female,
  'male' => CharacterGender.male,
  'genderless' => CharacterGender.genderless,
  _ => CharacterGender.unknown,
};
