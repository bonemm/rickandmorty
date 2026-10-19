import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/config/dependencies.dart';
import 'package:rick_and_morty/data/services/api_exception.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/character_details/widgets/character_details_screen.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/utils/result.dart';

import '../../fakes/fake_characters_repository.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  late AppDependencies dependencies;

  const character = Character(
    id: 1,
    name: 'Rick Sanchez',
    status: CharacterStatus.alive,
    species: 'Human',
    type: '',
    gender: CharacterGender.male,
    origin: 'Earth (C-137)',
    location: 'Citadel of Ricks',
    imageUrl: 'https://rickandmortyapi.com/api/character/avatar/1.jpeg',
    episodeCount: 51,
  );

  setUp(() async {
    dependencies = await createTestDependencies(
      charactersRepository: FakeCharactersRepository((_) async => const Failure(NetworkException('unused'))),
    );
  });

  testWidgets('показывает все поля, которые требует ТЗ', (tester) async {
    await tester.pumpWithDependencies(const CharacterDetailsScreen(character: character), dependencies);

    expect(find.text('Rick Sanchez'), findsOneWidget);
    expect(find.text('Жив'), findsOneWidget);
    expect(find.text('Человек'), findsOneWidget);
    expect(find.text('Earth (C-137)'), findsOneWidget);
    expect(find.text('Citadel of Ricks'), findsOneWidget);
    expect(find.text('51 эпизод'), findsOneWidget);
    // Пустой подвид не выводится.
    expect(find.text(AppStrings.type), findsNothing);
  });

  testWidgets('звезда добавляет персонажа в общее избранное', (tester) async {
    await tester.pumpWithDependencies(const CharacterDetailsScreen(character: character), dependencies);

    await tester.tap(find.byTooltip(AppStrings.addToFavorites));
    await tester.pumpAndSettle();

    expect(dependencies.favoritesRepository.isFavorite(character.id), isTrue);
    expect(find.byTooltip(AppStrings.removeFromFavorites), findsOneWidget);
  });
}
