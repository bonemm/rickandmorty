import 'package:rickandmorty_test/data/repositories/character_repository.dart';
import 'package:rickandmorty_test/data/repositories/favorites_repository.dart';
import 'package:rickandmorty_test/ui/theme/theme_service.dart';

class DIContainer {
  late final FavoritesRepository favoritesRepository;
  late final StarredCharactersRepository starredCharactersRepository;
  late final ThemeService themeService;
  DIContainer() {
    favoritesRepository = FavoritesRepository();
    starredCharactersRepository = StarredCharactersRepository();
    themeService = ThemeService();
  }
}
