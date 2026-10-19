import 'package:flutter/widgets.dart';
import 'package:rick_and_morty/ui/theme_mode/view_models/theme_mode_view_model.dart';

/// Даёт кнопкам переключения темы доступ к [ThemeModeViewModel] на любом экране.
class ThemeModeScope extends InheritedWidget {
  const ThemeModeScope({required this.viewModel, required super.child, super.key});

  final ThemeModeViewModel viewModel;

  static ThemeModeViewModel of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ThemeModeScope>();
    if (scope == null) throw FlutterError('ThemeModeScope.of() вызван вне ThemeModeScope.');
    return scope.viewModel;
  }

  @override
  bool updateShouldNotify(ThemeModeScope oldWidget) => !identical(viewModel, oldWidget.viewModel);
}
