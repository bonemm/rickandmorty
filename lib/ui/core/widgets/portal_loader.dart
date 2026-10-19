import 'package:flutter/material.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';

/// Полноэкранная загрузка: портал из мультсериала.
class PortalLoader extends StatelessWidget {
  const PortalLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/portal.webp', width: 160, height: 160, excludeFromSemantics: true),
          const SizedBox(height: 12),
          Text(
            AppStrings.loading,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
