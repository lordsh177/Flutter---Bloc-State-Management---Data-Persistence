import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/constants.dart';
import 'data/models/todo_item.dart';
import 'data/models/repositories/todo_repository.dart';
import 'logic/cubit/todo_cubit.dart';
import 'logic/cubit/theme_cubit.dart';
import 'presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter<TodoItem>(TodoItemAdapter());

  final box = await Hive.openBox<TodoItem>(Constants.hiveBoxName);
  final settings = await Hive.openBox(Constants.settingsBoxName);

  final repo = TodoRepository(box);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<TodoCubit>(create: (_) => TodoCubit(repository: repo)),
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(settings)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  ThemeData _lightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      cardColor: Colors.white,
      scaffoldBackgroundColor: Colors.grey.shade50,
    );
  }

  ThemeData _darkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: Brightness.dark,
      ),
      cardColor: Colors.grey.shade900,
      scaffoldBackgroundColor: Colors.black,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp(
          title: 'Flutter Bloc Todo List',
          debugShowCheckedModeBanner: false,
          theme: _lightTheme(),
          darkTheme: _darkTheme(),
          themeMode: themeState.isDark ? ThemeMode.dark : ThemeMode.light,
          home: const HomePage(),
        );
      },
    );
  }
}
