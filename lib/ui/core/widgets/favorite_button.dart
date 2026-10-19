import 'package:flutter/material.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';

/// Звезда избранного с «пружинящей» анимацией при переключении.
///
/// Полупрозрачная подложка сохраняет контраст поверх любой картинки.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({required this.isFavorite, required this.onPressed, super.key});

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: isFavorite ? AppStrings.removeFromFavorites : AppStrings.addToFavorites,
      isSelected: isFavorite,
      onPressed: onPressed,
      style: IconButton.styleFrom(backgroundColor: colorScheme.surface.withValues(alpha: 0.72)),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutBack,
        transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
        child: isFavorite
            ? const Icon(Icons.star_rounded, key: ValueKey(true), color: Colors.amber)
            : Icon(Icons.star_outline_rounded, key: const ValueKey(false), color: colorScheme.onSurface),
      ),
    );
  }
}
