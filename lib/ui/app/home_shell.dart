import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rick_and_morty/config/dependencies_scope.dart';
import 'package:rick_and_morty/ui/characters/view_models/characters_view_model.dart';
import 'package:rick_and_morty/ui/characters/widgets/characters_screen.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/favorites/view_models/favorites_view_model.dart';
import 'package:rick_and_morty/ui/favorites/widgets/favorites_screen.dart';

/// Нижняя навигация между каталогом и избранным.
///
/// ViewModel вкладок живут здесь, а [IndexedStack] держит оба экрана в дереве,
/// поэтому при переключении вкладок не теряются ни прокрутка, ни поисковый запрос.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final CharactersViewModel _charactersViewModel;
  late final FavoritesViewModel _favoritesViewModel;
  var _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    final dependencies = DependenciesScope.of(context);
    _charactersViewModel = CharactersViewModel(
      charactersRepository: dependencies.charactersRepository,
      favoritesRepository: dependencies.favoritesRepository,
    );
    _favoritesViewModel = FavoritesViewModel(
      favoritesRepository: dependencies.favoritesRepository,
      settingsRepository: dependencies.settingsRepository,
    );
    unawaited(_charactersViewModel.load());
  }

  @override
  void dispose() {
    _charactersViewModel.dispose();
    _favoritesViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          // Персонаж может быть на обеих вкладках, а Hero-теги в пределах экрана должны быть уникальны —
          // поэтому Hero-анимации включены только у видимой вкладки.
          HeroMode(
            enabled: _tabIndex == 0,
            child: CharactersScreen(viewModel: _charactersViewModel),
          ),
          HeroMode(
            enabled: _tabIndex == 1,
            child: FavoritesScreen(viewModel: _favoritesViewModel),
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _favoritesViewModel,
        builder: (context, _) {
          final favoritesCount = _favoritesViewModel.count;
          return NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (index) => setState(() => _tabIndex = index),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.people_outline_rounded),
                selectedIcon: Icon(Icons.people_rounded),
                label: AppStrings.charactersTab,
              ),
              NavigationDestination(
                icon: Badge.count(
                  count: favoritesCount,
                  isLabelVisible: favoritesCount > 0,
                  child: const Icon(Icons.star_outline_rounded),
                ),
                selectedIcon: Badge.count(
                  count: favoritesCount,
                  isLabelVisible: favoritesCount > 0,
                  child: const Icon(Icons.star_rounded),
                ),
                label: AppStrings.favoritesTab,
              ),
            ],
          );
        },
      ),
    );
  }
}
