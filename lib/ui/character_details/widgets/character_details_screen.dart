import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rick_and_morty/config/dependencies_scope.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/character_details/view_models/character_details_view_model.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/widgets/character_card.dart';
import 'package:rick_and_morty/ui/core/widgets/character_image.dart';
import 'package:rick_and_morty/ui/core/widgets/favorite_button.dart';
import 'package:rick_and_morty/ui/core/widgets/status_badge.dart';

class CharacterDetailsScreen extends StatefulWidget {
  const CharacterDetailsScreen({required this.character, super.key});

  final Character character;

  /// Экран открывается поверх списка, поэтому при возврате список остаётся
  /// в прежнем состоянии: позиция прокрутки, поисковый запрос и загруженные страницы.
  static Route<void> route(Character character) =>
      MaterialPageRoute(builder: (_) => CharacterDetailsScreen(character: character));

  @override
  State<CharacterDetailsScreen> createState() => _CharacterDetailsScreenState();
}

class _CharacterDetailsScreenState extends State<CharacterDetailsScreen> {
  late final CharacterDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CharacterDetailsViewModel(
      character: widget.character,
      favoritesRepository: DependenciesScope.of(context).favoritesRepository,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.character;
    final theme = Theme.of(context);
    final overlayButtonStyle = IconButton.styleFrom(backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.72));
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: math.min(MediaQuery.sizeOf(context).width, 420),
            leading: Padding(
              padding: const EdgeInsets.all(4),
              child: BackButton(style: overlayButtonStyle),
            ),
            actions: [
              ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) => FavoriteButton(
                  isFavorite: _viewModel.isFavorite,
                  onPressed: () => unawaited(_viewModel.toggleFavorite()),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: characterHeroTag(character.id),
                transitionOnUserGestures: true,
                child: CharacterImage(url: character.imageUrl),
              ),
            ),
          ),
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.list(
                children: [
                  Text(character.name, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  StatusBadge(status: character.status, gender: character.gender, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.pets_outlined,
                            label: AppStrings.species,
                            value: AppStrings.speciesLabel(character.species),
                          ),
                          if (character.type.isNotEmpty)
                            _InfoRow(icon: Icons.label_outline_rounded, label: AppStrings.type, value: character.type),
                          _InfoRow(
                            icon: Icons.wc_rounded,
                            label: AppStrings.gender,
                            value: AppStrings.genderLabel(character.gender),
                          ),
                          _InfoRow(
                            icon: Icons.public_rounded,
                            label: AppStrings.origin,
                            value: AppStrings.placeLabel(character.origin),
                          ),
                          _InfoRow(
                            icon: Icons.place_outlined,
                            label: AppStrings.location,
                            value: AppStrings.placeLabel(character.location),
                          ),
                          _InfoRow(
                            icon: Icons.movie_outlined,
                            label: AppStrings.appearances,
                            value: AppStrings.episodes(character.episodeCount),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label),
      titleTextStyle: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      subtitle: Text(value),
      subtitleTextStyle: theme.textTheme.bodyLarge,
    );
  }
}
