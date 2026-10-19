import 'package:flutter/material.dart';
import 'package:rick_and_morty/domain/models/character.dart';

/// Семантические цвета статусов, контрастные и в светлой, и в тёмной теме.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({required this.alive, required this.dead, required this.unknown});

  static const light = StatusColors(alive: Color(0xFF2E7D32), dead: Color(0xFFC62828), unknown: Color(0xFF616161));
  static const dark = StatusColors(alive: Color(0xFFA5D6A7), dead: Color(0xFFEF9A9A), unknown: Color(0xFFBDBDBD));

  final Color alive;
  final Color dead;
  final Color unknown;

  static StatusColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<StatusColors>() ?? (theme.brightness == Brightness.dark ? dark : light);
  }

  Color forStatus(CharacterStatus status) => switch (status) {
    CharacterStatus.alive => alive,
    CharacterStatus.dead => dead,
    CharacterStatus.unknown => unknown,
  };

  @override
  StatusColors copyWith({Color? alive, Color? dead, Color? unknown}) =>
      StatusColors(alive: alive ?? this.alive, dead: dead ?? this.dead, unknown: unknown ?? this.unknown);

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      alive: Color.lerp(alive, other.alive, t)!,
      dead: Color.lerp(dead, other.dead, t)!,
      unknown: Color.lerp(unknown, other.unknown, t)!,
    );
  }
}
