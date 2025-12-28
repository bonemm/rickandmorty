import 'package:flutter/material.dart';
import 'package:rickandmorty_test/app_strings.dart';
import 'package:rickandmorty_test/ui/characters_screen/characters_wm.dart';
import 'package:rickandmorty_test/ui/widgets/character_card.dart';
import 'package:rickandmorty_test/ui/widgets/custom_appbar.dart';

class CharactersScreen extends StatelessWidget {
  const CharactersScreen({required this.wm, super.key});

  final CharactersWM wm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: AppStrings.characters),
      body: ValueListenableBuilder(
        valueListenable: wm.state,
        builder: (_, state, _) {
          return switch (state) {
            ViewModelState.loading => Center(child: CircularProgressIndicator()),
            ViewModelState.success => _GridBody(wm: wm),
            ViewModelState.error => Center(child: Text(wm.errorMessage, textAlign: TextAlign.center)),
            ViewModelState.idle => Center(child: Image.asset('assets/portal.gif', width: 200, height: 200)),
          };
        },
      ),
    );
  }
}

class _GridBody extends StatefulWidget {
  const _GridBody({required this.wm});

  final CharactersWM wm;

  @override
  State<_GridBody> createState() => _GridBodyState();
}

class _GridBodyState extends State<_GridBody> {
  final _scrollController = ScrollController();
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() async {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      setState(() {
        isLoading = true;
      });
      await widget.wm.loadNextPage();
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.wm.characters,
      builder: (_, value, _) {
        return GridView.builder(
          controller: _scrollController,
          itemCount: isLoading ? value.length + 2 : value.length,
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            if (index < value.length) {
              return CharacterCard(
                characterInfo: value[index].character,
                isFavorite: value[index].isFavorite,
                onLikeTap: () => widget.wm.onLikePressed(value[index].character),
              );
            } else {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
          },
        );
      },
    );
  }
}
