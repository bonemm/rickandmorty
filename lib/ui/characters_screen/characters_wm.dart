import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:rickandmorty_test/app_strings.dart';
import 'package:rickandmorty_test/data/network/http_cient.dart';
import 'package:rickandmorty_test/data/network/models/characters_response.dart';
import 'package:rickandmorty_test/data/network/models/starred_character_entity.dart';
import 'package:rickandmorty_test/data/repositories/character_repository.dart';
import 'package:rickandmorty_test/data/repositories/favorites_repository.dart';

enum ViewModelState {
  idle,
  loading,
  success,
  error,
}

class CharactersWM {
  final FavoritesRepository _favoritesRepository;
  final StarredCharactersRepository _charactersRepository;

  CharactersWM(this._favoritesRepository, this._charactersRepository) {
    _favoritesRepository.favoritesListenable.addListener(_onFavoritesChanged);
    _charactersRepository.starredListanable.addListener(_onCaractersListChanged);
    loadCharacters();
  }

  String _errorMessage = '';

  final _wmState = ValueNotifier<ViewModelState>(ViewModelState.idle);
  final _starred = ValueNotifier<List<StarredCharacterEntity>>([]);

  ValueListenable<ViewModelState> get state => _wmState;
  ValueListenable<List<StarredCharacterEntity>> get characters => _starred;

  String get errorMessage => _errorMessage;

  Future<void> loadCharacters() async {
    _wmState.value = ViewModelState.loading;
    try {
      await _charactersRepository.loadCharacters();
      _wmState.value = ViewModelState.success;
    } on HttpException catch (e) {
      log(e.toString());
      _errorMessage = AppStrings.connectionError;
      _wmState.value = ViewModelState.error;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: $e';
      _wmState.value = ViewModelState.error;
    }
  }

  void _onCaractersListChanged() {
    _starred.value = _charactersRepository.starredListanable.value;
  }

  Future<void> loadNextPage() async {
    try {
      await _charactersRepository.loadNextPage();
    } catch (e) {
      log(e.toString());
    }
  }

  // обновляем статусы персонажей после изменения избранных
  void _updateCompinedCharacters() {
    final favorites = _favoritesRepository.favoritesListenable.value;
    final updated = _starred.value
        .map(
          (element) => StarredCharacterEntity(
            character: element.character,
            isFavorite: favorites.contains(element.character),
          ),
        )
        .toList();
    _charactersRepository.updateCompinedCharacters(updated);
  }

  void onLikePressed(Character character) {
    _favoritesRepository.toggleFavorite(character);
  }

  void _onFavoritesChanged() {
    _updateCompinedCharacters();
  }

  void dispose() {
    _favoritesRepository.favoritesListenable.removeListener(_onFavoritesChanged);
    _charactersRepository.starredListanable.removeListener(_onCaractersListChanged);
  }
}
