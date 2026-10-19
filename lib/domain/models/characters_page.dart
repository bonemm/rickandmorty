import 'package:flutter/foundation.dart';
import 'package:rick_and_morty/domain/models/character.dart';

/// Одна страница списка персонажей.
@immutable
class CharactersPage {
  const CharactersPage({
    required this.characters,
    required this.page,
    required this.totalPages,
    this.isFromCache = false,
  });

  final List<Character> characters;

  /// Номер страницы, начиная с 1.
  final int page;
  final int totalPages;

  /// Страница взята из локального кэша, потому что сеть недоступна.
  final bool isFromCache;

  bool get hasNext => page < totalPages;
}
