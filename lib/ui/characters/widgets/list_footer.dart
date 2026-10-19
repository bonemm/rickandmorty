import 'package:flutter/material.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';

/// Подвал списка: догрузка, ошибка догрузки с повтором или конец списка.
class ListFooter extends StatelessWidget {
  const ListFooter({
    required this.isLoading,
    required this.error,
    required this.hasMore,
    required this.onRetry,
    super.key,
  });

  final bool isLoading;
  final Exception? error;
  final bool hasMore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryStyle = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final child = switch ((isLoading, error, hasMore)) {
      (true, _, _) => const CircularProgressIndicator(),
      (_, final Exception error, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${AppStrings.loadMoreFailed}. ${AppStrings.error(error)}',
            textAlign: TextAlign.center,
            style: secondaryStyle,
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text(AppStrings.retry),
          ),
        ],
      ),
      (_, _, false) => Text(AppStrings.endOfList, style: secondaryStyle),
      // Страницы ещё есть: догрузка начнётся сама при приближении к концу списка.
      _ => const SizedBox.shrink(),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Center(child: child),
    );
  }
}
