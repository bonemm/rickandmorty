import 'package:flutter/material.dart';
import 'package:rickandmorty_test/app_strings.dart';
import 'package:rickandmorty_test/di/dependencies_scope.dart';
import 'package:rickandmorty_test/ui/favorites_screen/favorites_screen.dart';
import 'package:rickandmorty_test/ui/characters_screen/characters_screen.dart';
import 'package:rickandmorty_test/ui/characters_screen/characters_wm.dart';
import 'package:rickandmorty_test/ui/favorites_screen/favorites_wm.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final List<Widget> _pages;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    var favoritesRepository = DependenciesScope.of(context).favoritesRepository;
    var starredCharactersRepository = DependenciesScope.of(context).starredCharactersRepository;

    _pages = [
      CharactersScreen(wm: CharactersWM(favoritesRepository, starredCharactersRepository)),
      FavoritesScreen(wm: FavoritesWm(favoritesRepository)),
    ];
  }

  int _selectedTab = 0;
  void _onTapPanel(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: _onTapPanel,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            activeIcon: Icon(Icons.list),
            label: AppStrings.characters,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star_border),
            activeIcon: Icon(Icons.star),
            label: AppStrings.favorites,
          ),
        ],
      ),
    );
  }
}
