import 'package:flutter/material.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/core/widgets/character_card.dart';

/// Адаптивная сетка карточек: число колонок зависит от ширины экрана.
class CharactersSliverGrid extends StatelessWidget {
  const CharactersSliverGrid({
    required this.characters,
    required this.isFavorite,
    required this.onCharacterTap,
    required this.onFavoritePressed,
    super.key,
  });

  final List<Character> characters;
  final bool Function(int characterId) isFavorite;
  final ValueChanged<Character> onCharacterTap;
  final ValueChanged<Character> onFavoritePressed;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: characters.length,
        itemBuilder: (context, index) {
          final character = characters[index];
          return CharacterCard(
            key: ValueKey(character.id),
            character: character,
            isFavorite: isFavorite(character.id),
            onTap: () => onCharacterTap(character),
            onFavoritePressed: () => onFavoritePressed(character),
          );
        },
      ),
    );
  }
}
