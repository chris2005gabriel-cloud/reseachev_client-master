import 'package:flutter/material.dart';
import 'package:reseachev_client/screens/affichage_plog.dart';
import 'package:reseachev_client/utils/gestion_theme.dart';
import 'package:reseachev_client/services/api/config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Flutter Demo',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,

            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.cyan.shade100,
              brightness: Brightness.light,
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.cyan,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),

            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.cyan.shade500,
              indicatorColor: Colors.cyan.shade100,
              iconTheme: WidgetStateProperty.all(
                const IconThemeData(color: Colors.black),
              ),
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(color: Colors.black),
              ),
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.cyan.shade100,
              brightness: Brightness.dark,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.grey.shade900,
              indicatorColor: Colors.cyan.shade100,
              iconTheme: WidgetStateProperty.all(
                const IconThemeData(color: Colors.white),
              ),
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(color: Colors.white),
              ),
            ),
          ),
          themeMode: themeMode,
          home: const PageLogP(),
        );
      },
    );
  }
}
