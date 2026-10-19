import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rick_and_morty/config/dependencies_scope.dart';

/// Аватар персонажа с дисковым кэшем — картинки доступны и без сети.
class CharacterImage extends StatelessWidget {
  const CharacterImage({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: DependenciesScope.of(context).imageCacheManager,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, _) => ColoredBox(color: colorScheme.surfaceContainerHighest),
      errorWidget: (_, _, _) => ColoredBox(
        color: colorScheme.surfaceContainerHighest,
        child: Icon(Icons.image_not_supported_outlined, color: colorScheme.outline),
      ),
    );
  }
}
