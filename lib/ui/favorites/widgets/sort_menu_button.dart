import 'package:flutter/material.dart';
import 'package:rick_and_morty/domain/models/favorites_sort.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';

/// Меню сортировки с отметкой текущего режима.
class SortMenuButton extends StatelessWidget {
  const SortMenuButton({required this.selected, required this.onSelected, super.key});

  final FavoritesSort selected;
  final ValueChanged<FavoritesSort> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<FavoritesSort>(
      tooltip: AppStrings.sort,
      icon: const Icon(Icons.sort_rounded),
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final sort in FavoritesSort.values)
          CheckedPopupMenuItem(value: sort, checked: sort == selected, child: Text(AppStrings.sortLabel(sort))),
      ],
    );
  }
}
