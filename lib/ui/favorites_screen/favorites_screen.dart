import 'package:flutter/material.dart';
import 'package:rickandmorty_test/app_strings.dart';
import 'package:rickandmorty_test/ui/favorites_screen/favorites_wm.dart';
import 'package:rickandmorty_test/ui/widgets/character_card.dart';
import 'package:rickandmorty_test/ui/widgets/custom_appbar.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({required this.wm, super.key});

  final FavoritesWm wm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: AppStrings.favorites,
        leading: IconButton(
          icon: const Icon(Icons.sort),
          onPressed: () => _showSortingDialog(context, wm),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: wm.favCharacters,
        builder: (_, characters, _) {
          if (characters.isEmpty) {
            return Center(child: Text('Список пуст'));
          } else {
            return FavoritesGrid(
              wm: wm,
            );
          }
        },
      ),
    );
  }
}

void _showSortingDialog(BuildContext context, FavoritesWm wm) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text(AppStrings.sort),
        actionsAlignment: MainAxisAlignment.start,
        actionsOverflowAlignment: OverflowBarAlignment.start,
        actions: [
          TextButton(
            onPressed: () {
              wm.changeSortMode(SortMode.none);
              Navigator.pop(context);
            },
            child: const Text(AppStrings.sortByAdded),
          ),
          TextButton(
            onPressed: () {
              wm.changeSortMode(SortMode.byName);
              Navigator.pop(context);
            },
            child: const Text(AppStrings.sortByName),
          ),
          TextButton(
            onPressed: () {
              wm.changeSortMode(SortMode.byStatus);
              Navigator.pop(context);
            },
            child: const Text(AppStrings.sortByStatus),
          ),
        ],
      );
    },
  );
}

class FavoritesGrid extends StatelessWidget {
  const FavoritesGrid({required this.wm, super.key});

  final FavoritesWm wm;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: wm.favCharacters.value.length,
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        var character = wm.favCharacters.value[index];
        return CharacterCard(
          characterInfo: character,
          isFavorite: wm.isFavorite(character),
          onLikeTap: () => wm.onLikePressed(character),
        );
      },
    );
  }
}
