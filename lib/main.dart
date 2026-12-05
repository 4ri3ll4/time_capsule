import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/auth_gate.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const TimeCapsuleApp());
}

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class TimeCapsuleApp extends StatelessWidget {
  const TimeCapsuleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, currentMode, __) {
        return MaterialApp(
          title: 'Time Capsule',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            colorSchemeSeed: AppTheme.navy,
            scaffoldBackgroundColor: AppTheme.cream,
            useMaterial3: true,
            textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Inter'),
            cardColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppTheme.navy,
              foregroundColor: Colors.white,
              iconTheme: IconThemeData(color: Colors.white),
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorSchemeSeed: AppTheme.gold,
            scaffoldBackgroundColor: const Color(0xFF0F1722),
            useMaterial3: true,
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
            cardColor: const Color(0xFF1A2A3A),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F1722),
              foregroundColor: Colors.white,
              iconTheme: IconThemeData(color: Colors.white),
            ),
          ),
          home: const AuthGate(),
        );
      },
    );
  }
}