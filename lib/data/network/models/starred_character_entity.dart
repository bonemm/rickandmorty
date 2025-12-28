import 'package:rickandmorty_test/data/network/models/characters_response.dart';

class StarredCharacterEntity {
  final Character character;

  final bool isFavorite;

  StarredCharacterEntity({required this.character, this.isFavorite = false});

  factory StarredCharacterEntity.fromJson(Map<String, dynamic> json) {
    return StarredCharacterEntity(
      character: Character.fromJson(json['character']),
      isFavorite: json['isFavorite'] ?? false,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'character': character.toJson(),
      'isFavorite': isFavorite,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StarredCharacterEntity &&
          runtimeType == other.runtimeType &&
          character.id == other.character.id &&
          character.name == other.character.name &&
          isFavorite == other.isFavorite;

  @override
  int get hashCode {
    return Object.hash(character, isFavorite);
  }
}
