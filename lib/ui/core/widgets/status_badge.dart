import 'package:flutter/material.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/themes/status_colors.dart';

/// Цветная точка и подпись статуса персонажа.
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, required this.gender, this.style, super.key});

  final CharacterStatus status;
  final CharacterGender gender;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = StatusColors.of(context).forStatus(status);
    final textStyle = style ?? Theme.of(context).textTheme.labelMedium;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            AppStrings.statusLabel(status, gender),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
