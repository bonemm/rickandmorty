import 'package:flutter/material.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/core/widgets/character_image.dart';
import 'package:rick_and_morty/ui/core/widgets/favorite_button.dart';
import 'package:rick_and_morty/ui/core/widgets/status_badge.dart';

/// Hero-тег картинки: общий для карточки и экрана деталей.
String characterHeroTag(int characterId) => 'character-image-$characterId';

class CharacterCard extends StatelessWidget {
  const CharacterCard({
    required this.character,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoritePressed,
    super.key,
  });

  final Character character;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoritePressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Hero(
                  tag: characterHeroTag(character.id),
                  transitionOnUserGestures: true,
                  child: CharacterImage(url: character.imageUrl),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      character.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    StatusBadge(status: character.status, gender: character.gender),
                  ],
                ),
              ),
            ],
          ),
          // Ripple рисуется поверх картинки, поэтому InkWell лежит отдельным слоем.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: FavoriteButton(isFavorite: isFavorite, onPressed: onFavoritePressed),
          ),
        ],
      ),
    );
  }
}
