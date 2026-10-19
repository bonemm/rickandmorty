import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/character_details/widgets/character_details_screen.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/widgets/characters_sliver_grid.dart';
import 'package:rick_and_morty/ui/core/widgets/message_view.dart';
import 'package:rick_and_morty/ui/favorites/view_models/favorites_view_model.dart';
import 'package:rick_and_morty/ui/favorites/widgets/sort_menu_button.dart';
import 'package:rick_and_morty/ui/theme_mode/widgets/theme_mode_button.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({required this.viewModel, super.key});

  final FavoritesViewModel viewModel;

  Future<void> _remove(BuildContext context, Character character) async {
    final messenger = ScaffoldMessenger.of(context);
    final undo = await viewModel.remove(character);
    if (undo == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppStrings.removedFromFavorites(character.name)),
          action: SnackBarAction(label: AppStrings.undo, onPressed: undo),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.favoritesTab),
          actions: [
            if (viewModel.characters.isNotEmpty)
              SortMenuButton(selected: viewModel.sort, onSelected: (sort) => unawaited(viewModel.setSort(sort))),
            const ThemeModeButton(),
          ],
        ),
        body: viewModel.characters.isEmpty
            ? const MessageView(
                icon: Icons.star_outline_rounded,
                title: AppStrings.emptyFavoritesTitle,
                subtitle: AppStrings.emptyFavoritesHint,
              )
            : CustomScrollView(
                slivers: [
                  CharactersSliverGrid(
                    characters: viewModel.characters,
                    isFavorite: (_) => true,
                    onCharacterTap: (character) =>
                        unawaited(Navigator.of(context).push(CharacterDetailsScreen.route(character))),
                    onFavoritePressed: (character) => unawaited(_remove(context, character)),
                  ),
                ],
              ),
      ),
    );
  }
}
