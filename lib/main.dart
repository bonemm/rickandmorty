import 'package:flutter/material.dart';
import 'package:rickandmorty_test/di/dependencies_scope.dart';
import 'package:rickandmorty_test/di/di_container.dart';
import 'package:rickandmorty_test/home_screen.dart';
import 'package:rickandmorty_test/ui/theme/theme_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final DIContainer dependencies;
  late final ThemeService themeService;

  @override
  void initState() {
    super.initState();
    dependencies = DIContainer();
    themeService = dependencies.themeService;
  }

  @override
  Widget build(BuildContext context) {
    return DependenciesScope(
      dependencies: dependencies,
      child: ListenableBuilder(
        listenable: themeService,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            themeMode: themeService.themeMode,
            theme: lightTheme,
            darkTheme: darkTheme,
            home: HomeScreen(),
          );
        },
      ),
    );
  }
}
