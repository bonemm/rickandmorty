import 'package:flutter/widgets.dart';
import 'package:rick_and_morty/config/dependencies.dart';
import 'package:rick_and_morty/ui/app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Хранилище загружается до первого кадра (пока виден нативный сплэш),
  // поэтому сохранённая тема применяется сразу, а репозитории не знают про асинхронную инициализацию.
  final dependencies = await AppDependencies.create();
  runApp(App(dependencies: dependencies));
}
