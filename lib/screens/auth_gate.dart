import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/capsule_repository.dart';
import '../repositories/photo_repository.dart';
import '../repositories/user_repository.dart';
import '../state/capsule_state.dart';
import '../state/user_state.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return MultiProvider(
          key: ValueKey(user.uid), // 👈 ADD THIS KEY
          providers: [
            ChangeNotifierProvider(create: (_) => UserState(UserRepository(user.uid), PhotoRepository())),
            ChangeNotifierProvider(create: (_) => CapsuleState(CapsuleRepository(user.uid))),
          ],
          child: const HomeScreen(),
        );
      },
    );
  }
}