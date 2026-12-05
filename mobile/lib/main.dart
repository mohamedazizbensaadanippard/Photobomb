import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/photos_provider.dart';
import 'screens/gallery_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/photo_service.dart';
import 'services/token_storage.dart';
import 'services/user_service.dart';
import 'widgets/common.dart';

const Color rouille = Color(0xFFA8391D);
const Color fondChaud = Color(0xFFFFF4F1);

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');

  // Câblage des services : un seul ApiClient partagé
  final storage = SecureTokenStorage();
  final api = ApiClient(tokenStorage: storage);
  final userService = UserService(api);
  final photoService = PhotoService(api);
  final auth = AuthProvider(
    authService: AuthService(api),
    userService: userService,
    storage: storage,
  );
  final photos = PhotosProvider(photoService);

  // 401 sur une route protégée = déconnexion automatique
  api.onUnauthorized = auth.gererNonAutorise;
  // Déconnexion : on vide les photos et la pile de navigation (retour à l'écran de connexion)
  auth.onLoggedOut = () {
    photos.vider();
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  };
  auth.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<PhotosProvider>.value(value: photos),
        Provider<PhotoService>.value(value: photoService),
        Provider<UserService>.value(value: userService),
      ],
      child: const PhotoBombApp(),
    ),
  );
}

ThemeData construireTheme() {
  final couleurs = ColorScheme.fromSeed(seedColor: rouille).copyWith(primary: rouille);
  return ThemeData(
    useMaterial3: true,
    colorScheme: couleurs,
    scaffoldBackgroundColor: fondChaud,
    appBarTheme: const AppBarTheme(
      backgroundColor: fondChaud,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}

class PhotoBombApp extends StatelessWidget {
  const PhotoBombApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhotoBomb!',
      debugShowCheckedModeBanner: false,
      theme: construireTheme(),
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      home: const AuthGate(),
    );
  }
}

/// Écran racine : connexion ou galerie selon la session (US-M03, US-M05).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);
    switch (status) {
      case AuthStatus.inconnu:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.connecte:
        return const GalleryScreen();
      case AuthStatus.deconnecte:
        return const LoginScreen();
    }
  }
}
