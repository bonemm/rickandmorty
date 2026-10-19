import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/character_details/widgets/character_details_screen.dart';
import 'package:rick_and_morty/ui/characters/view_models/characters_view_model.dart';
import 'package:rick_and_morty/ui/characters/widgets/list_footer.dart';
import 'package:rick_and_morty/ui/characters/widgets/offline_banner.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/widgets/characters_sliver_grid.dart';
import 'package:rick_and_morty/ui/core/widgets/message_view.dart';
import 'package:rick_and_morty/ui/core/widgets/portal_loader.dart';
import 'package:rick_and_morty/ui/theme_mode/widgets/theme_mode_button.dart';

/// Каталог: поиск по имени, бесконечная прокрутка, pull-to-refresh.
class CharactersScreen extends StatefulWidget {
  const CharactersScreen({required this.viewModel, super.key});

  final CharactersViewModel viewModel;

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  /// Следующая страница запрашивается заранее — когда до конца списка остаётся пара рядов.
  static const _loadMoreThreshold = 600.0;
  static const _searchBarHeight = 72.0;

  final _scrollController = ScrollController();
  late final TextEditingController _searchController;

  CharactersViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: _viewModel.query);
    _scrollController.addListener(_maybeLoadMore);
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    // Если контент не заполнил экран (планшет, мало результатов), прокрутки не будет —
    // поэтому после каждого изменения проверяем, не пора ли догрузить следующую страницу.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeLoadMore();
    });
  }

  void _maybeLoadMore() {
    // После ошибки догрузка повторяется только по кнопке, а не при каждом скролле.
    if (!_scrollController.hasClients || _viewModel.loadMoreError != null) return;
    if (_scrollController.position.extentAfter < _loadMoreThreshold) unawaited(_viewModel.loadMore());
  }

  Future<void> _refresh() async {
    final error = await _viewModel.refresh();
    if (error == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${AppStrings.refreshFailed}. ${AppStrings.error(error)}')));
  }

  void _clearSearch() {
    _searchController.clear();
    _viewModel.submitSearch('');
  }

  void _openDetails(Character character) =>
      unawaited(Navigator.of(context).push(CharacterDetailsScreen.route(character)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refresh,
        edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight + _searchBarHeight,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              _buildAppBar(),
              if (_viewModel.isFromCache) const SliverToBoxAdapter(child: OfflineBanner()),
              ..._buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      snap: true,
      title: const Text(AppStrings.charactersTab),
      actions: const [ThemeModeButton()],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_searchBarHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, _) => SearchBar(
              controller: _searchController,
              hintText: AppStrings.searchHint,
              leading: const Icon(Icons.search_rounded),
              trailing: [
                if (value.text.isNotEmpty)
                  IconButton(
                    tooltip: AppStrings.clearSearch,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _clearSearch,
                  ),
              ],
              elevation: const WidgetStatePropertyAll(0),
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
              textInputAction: TextInputAction.search,
              onChanged: _viewModel.search,
              onSubmitted: _viewModel.submitSearch,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent() => switch (_viewModel.status) {
    CharactersStatus.loading => const [SliverFillRemaining(hasScrollBody: false, child: PortalLoader())],
    CharactersStatus.failure => [
      SliverFillRemaining(
        hasScrollBody: false,
        child: MessageView(
          icon: Icons.cloud_off_rounded,
          title: AppStrings.loadFailed,
          subtitle: AppStrings.error(_viewModel.error!),
          actionLabel: AppStrings.retry,
          onAction: _viewModel.load,
        ),
      ),
    ],
    CharactersStatus.empty => [
      SliverFillRemaining(
        hasScrollBody: false,
        child: MessageView(
          icon: Icons.search_off_rounded,
          title: AppStrings.nothingFound(_viewModel.query),
          subtitle: AppStrings.nothingFoundHint,
        ),
      ),
    ],
    CharactersStatus.success => [
      CharactersSliverGrid(
        characters: _viewModel.characters,
        isFavorite: _viewModel.isFavorite,
        onCharacterTap: _openDetails,
        onFavoritePressed: (character) => unawaited(_viewModel.toggleFavorite(character)),
      ),
      SliverToBoxAdapter(
        child: ListFooter(
          isLoading: _viewModel.isLoadingMore,
          error: _viewModel.loadMoreError,
          hasMore: _viewModel.hasMore,
          onRetry: _viewModel.loadMore,
        ),
      ),
    ],
  };
}
