import 'package:flutter/material.dart';
import 'pages/main_page.dart';
import 'services/favorite_service.dart';
import 'services/history_service.dart';
import 'services/theme_service.dart';
import 'services/reading_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await favorites.load();
  await history.load();
  await loadTheme();
  await reading.load();
  runApp(const BookApp());
}

class BookApp extends StatelessWidget {
  const BookApp({super.key});

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo, brightness: brightness),
  );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkMode,
      builder: (context, dark, _) => MaterialApp(
        title: 'My Book',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: const MainPage(),
      ),
    );
  }
}