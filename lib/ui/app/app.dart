import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rick_and_morty/config/dependencies.dart';
import 'package:rick_and_morty/config/dependencies_scope.dart';
import 'package:rick_and_morty/ui/app/home_shell.dart';
import 'package:rick_and_morty/ui/core/app_strings.dart';
import 'package:rick_and_morty/ui/core/themes/app_theme.dart';
import 'package:rick_and_morty/ui/theme_mode/view_models/theme_mode_view_model.dart';
import 'package:rick_and_morty/ui/theme_mode/widgets/theme_mode_scope.dart';

class App extends StatefulWidget {
  const App({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final ThemeModeViewModel _themeModeViewModel;

  @override
  void initState() {
    super.initState();
    _themeModeViewModel = ThemeModeViewModel(settingsRepository: widget.dependencies.settingsRepository);
  }

  @override
  void dispose() {
    _themeModeViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DependenciesScope(
      dependencies: widget.dependencies,
      child: ThemeModeScope(
        viewModel: _themeModeViewModel,
        child: ListenableBuilder(
          listenable: _themeModeViewModel,
          builder: (context, home) => MaterialApp(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _themeModeViewModel.themeMode,
            // Системные тексты Material-виджетов (подсказки, меню) — тоже на русском.
            locale: const Locale('ru'),
            supportedLocales: const [Locale('ru')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: home,
          ),
          child: const HomeShell(),
        ),
      ),
    );
  }
}
