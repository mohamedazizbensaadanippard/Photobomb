import 'package:flutter/material.dart';
import 'screens/landing_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/main_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/metadonnees_screen.dart';
import 'screens/albums_partages_screen.dart';
import 'theme.dart';

void main() {
  runApp(const PhotobombApp());
}

class PhotobombApp extends StatelessWidget {
  const PhotobombApp({super.key});

  @override
  Widget build(BuildContext context) {
    // l'application est reconstruite quand on change de mode (clair / sombre)
    return ValueListenableBuilder<bool>(
      valueListenable: modeSombre,
      builder: (context, sombre, _) {
        return MaterialApp(
          title: 'PhotoBomb!',
          theme: themePhotobomb(sombre: sombre),
          initialRoute: '/',
          routes: {
            '/': (context) => const LandingScreen(),
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const RegisterScreen(),
            '/home': (context) => const MainScreen(),
            '/profil': (context) => const ProfileScreen(),
            '/metadonnees': (context) => const MetadonneesScreen(),
            '/partages': (context) => const AlbumsPartagesScreen(),
          },
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
