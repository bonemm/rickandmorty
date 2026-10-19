import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/config/dependencies.dart';
import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/widgets/character_card.dart';
import 'package:rick_and_morty/utils/result.dart';

import '../../fakes/fake_characters_repository.dart';
import '../../helpers/characters.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  late AppDependencies dependencies;

  setUp(() async {
    dependencies = await createTestDependencies(
      charactersRepository: FakeCharactersRepository((_) async => const Failure(NetworkException('unused'))),
    );
  });

  Future<void> pumpCard(
    WidgetTester tester,
    Character character, {
    bool isFavorite = false,
    VoidCallback? onTap,
    VoidCallback? onFavoritePressed,
    double width = 180,
  }) => tester.pumpWithDependencies(
    Center(
      child: SizedBox(
        width: width,
        height: width / 0.72,
        child: CharacterCard(
          character: character,
          isFavorite: isFavorite,
          onTap: onTap ?? () {},
          onFavoritePressed: onFavoritePressed ?? () {},
        ),
      ),
    ),
    dependencies,
  );

  testWidgets('показывает имя и статус в согласовании с полом', (tester) async {
    await pumpCard(tester, makeCharacter(id: 4, name: 'Beth Smith', gender: CharacterGender.female));

    expect(find.text('Beth Smith'), findsOneWidget);
    expect(find.text('Жива'), findsOneWidget);
    expect(find.byTooltip(AppStrings.addToFavorites), findsOneWidget);
  });

  testWidgets('нажатие на звезду и на карточку обрабатываются раздельно', (tester) async {
    var cardTaps = 0;
    var favoriteTaps = 0;
    await pumpCard(
      tester,
      makeCharacter(id: 1, name: 'Rick Sanchez'),
      isFavorite: true,
      onTap: () => cardTaps++,
      onFavoritePressed: () => favoriteTaps++,
    );

    await tester.tap(find.byTooltip(AppStrings.removeFromFavorites));
    await tester.tap(find.byType(CharacterCard));

    expect(favoriteTaps, 1);
    expect(cardTaps, 1);
  });

  testWidgets('длинное имя обрезается, а не ломает вёрстку', (tester) async {
    await pumpCard(tester, makeCharacter(id: 1, name: 'Giant Assassin Hidden in the Statue of Liberty'), width: 140);

    expect(tester.takeException(), isNull);
  });
}
