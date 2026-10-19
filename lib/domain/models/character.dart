import 'package:flutter/foundation.dart';

enum CharacterStatus { alive, dead, unknown }

enum CharacterGender { female, male, genderless, unknown }

/// Персонаж — неизменяемая доменная модель. Про JSON и API ничего не знает.
@immutable
class Character {
  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.origin,
    required this.location,
    required this.imageUrl,
    required this.episodeCount,
  });

  final int id;
  final String name;
  final CharacterStatus status;
  final String species;

  /// Подвид (например, «Parasite»); у половины персонажей пустой.
  final String type;
  final CharacterGender gender;

  /// Название места происхождения.
  final String origin;

  /// Последняя известная локация.
  final String location;
  final String imageUrl;
  final int episodeCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Character &&
          other.id == id &&
          other.name == name &&
          other.status == status &&
          other.species == species &&
          other.type == type &&
          other.gender == gender &&
          other.origin == origin &&
          other.location == location &&
          other.imageUrl == imageUrl &&
          other.episodeCount == episodeCount;

  @override
  int get hashCode => Object.hash(id, name, status, species, type, gender, origin, location, imageUrl, episodeCount);

  @override
  String toString() => 'Character($id, $name)';
}
