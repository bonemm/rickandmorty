import 'package:flutter/foundation.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/domain/models/character.dart';

/// Детали персонажа. Данные приходят из списка — дополнительный запрос к API не нужен.
class CharacterDetailsViewModel extends ChangeNotifier {
  CharacterDetailsViewModel({required this.character, required this._favoritesRepository}) {
    _favoritesRepository.addListener(notifyListeners);
  }

  final Character character;
  final FavoritesRepository _favoritesRepository;

  bool get isFavorite => _favoritesRepository.isFavorite(character.id);

  Future<void> toggleFavorite() => _favoritesRepository.toggle(character);

  @override
  void dispose() {
    _favoritesRepository.removeListener(notifyListeners);
    super.dispose();
  }
}
