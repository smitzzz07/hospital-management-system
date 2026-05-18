import 'package:flutter/material.dart';

import 'core/services/supabase_service.dart';

import 'features/auth/presentation/welcome/welcome_screen.dart';

import 'theme/theme_controller.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return ValueListenableBuilder(
      valueListenable: themeNotifier,

      builder: (
        context,
        ThemeMode currentMode,
        _,
      ) {

        return MaterialApp(
          debugShowCheckedModeBanner: false,

          themeMode: currentMode,

          // LIGHT THEME
          theme: ThemeData(
            brightness: Brightness.light,

            primarySwatch: Colors.blue,

            scaffoldBackgroundColor:
                Colors.white,

            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            ),

            cardColor: Colors.white,

            textTheme:
                const TextTheme(
              bodyLarge: TextStyle(
                color: Colors.black,
              ),

              bodyMedium: TextStyle(
                color: Colors.black87,
              ),
            ),
          ),

          // DARK THEME
          darkTheme: ThemeData(
            brightness: Brightness.dark,

            primarySwatch: Colors.blue,

            scaffoldBackgroundColor:
                const Color(0xff081018),

            appBarTheme: const AppBarTheme(
              backgroundColor:
                  Color(0xff081018),

              foregroundColor: Colors.white,
              elevation: 0,
            ),

            cardColor:
                const Color(0xff111827),

            textTheme:
                const TextTheme(
              bodyLarge: TextStyle(
                color: Colors.white,
              ),

              bodyMedium: TextStyle(
                color: Colors.white70,
              ),
            ),
          ),

          home: const WelcomeScreen(),
        );
      },
    );
  }
}