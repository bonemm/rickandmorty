import 'package:flutter/widgets.dart';
import 'package:rick_and_morty/config/dependencies.dart';

/// Делает [AppDependencies] доступными в дереве виджетов.
class DependenciesScope extends InheritedWidget {
  const DependenciesScope({required this.dependencies, required super.child, super.key});

  final AppDependencies dependencies;

  /// Не подписывает виджет на изменения, поэтому можно вызывать в `initState`.
  static AppDependencies of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<DependenciesScope>();
    if (scope == null) throw FlutterError('DependenciesScope.of() вызван вне DependenciesScope.');
    return scope.dependencies;
  }

  @override
  bool updateShouldNotify(DependenciesScope oldWidget) => !identical(dependencies, oldWidget.dependencies);
}
