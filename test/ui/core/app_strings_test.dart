import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';

void main() {
  test('склоняет «эпизод» по числу', () {
    expect(
      [1, 2, 5, 11, 12, 21, 22, 25, 51, 111].map(AppStrings.episodes),
      [
        '1 эпизод',
        '2 эпизода',
        '5 эпизодов',
        '11 эпизодов',
        '12 эпизодов',
        '21 эпизод',
        '22 эпизода',
        '25 эпизодов',
        '51 эпизод',
        '111 эпизодов',
      ],
    );
  });

  test('согласует статус с полом персонажа', () {
    expect(AppStrings.statusLabel(CharacterStatus.alive, CharacterGender.female), 'Жива');
    expect(AppStrings.statusLabel(CharacterStatus.dead, CharacterGender.female), 'Мертва');
    expect(AppStrings.statusLabel(CharacterStatus.dead, CharacterGender.male), 'Мёртв');
    expect(AppStrings.statusLabel(CharacterStatus.alive, CharacterGender.genderless), 'Жив');
  });

  test('переводит известные значения API и не теряет неизвестные', () {
    expect(AppStrings.speciesLabel('Human'), 'Человек');
    expect(AppStrings.speciesLabel('Poopybutthole'), 'Poopybutthole');
    expect(AppStrings.placeLabel('unknown'), AppStrings.unknown);
    expect(AppStrings.placeLabel('Earth (C-137)'), 'Earth (C-137)');
  });
}
