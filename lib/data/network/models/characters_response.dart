class CharactersResponse {
  final List<Character> characters;
  final int totalPages;
  final String? nextPageUrl;
  final String? previousPageUrl;

  CharactersResponse({
    required this.characters,
    required this.totalPages,
    this.nextPageUrl,
    this.previousPageUrl,
  });

  factory CharactersResponse.fromJson(Map<String, dynamic> json) {
    final info = json['info'] as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>;

    return CharactersResponse(
      characters: results.map((characterJson) => Character.fromJson(characterJson)).toList(),
      totalPages: info['pages'] ?? 1,
      nextPageUrl: info['next'],
      previousPageUrl: info['prev'],
    );
  }
}

class Character {
  final int id;
  final String name;
  final String imageUrl;
  final String status;

  Character({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'],
      name: json['name'] ?? 'Unknown',
      imageUrl: json['image'] ?? '',
      status: json['status'] ?? 'Unknown',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': imageUrl,
      'status': status,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Character && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode {
    return Object.hash(id, name, imageUrl, status);
  }

  @override
  String toString() {
    return 'Character(id: $id, name: $name, status: $status, imageUrl: $imageUrl)';
  }
}
