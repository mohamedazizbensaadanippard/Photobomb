import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photobomb/models/user.dart';
import 'package:photobomb/providers/auth_provider.dart';
import 'package:photobomb/screens/login_screen.dart';
import 'package:photobomb/services/api_client.dart';
import 'package:photobomb/services/auth_service.dart';
import 'package:photobomb/services/token_storage.dart';
import 'package:photobomb/services/user_service.dart';
import 'package:provider/provider.dart';

/// Stockage en mémoire : les tests ne touchent ni au réseau ni au stockage sécurisé.
class MemoryTokenStorage implements TokenStorage {
  String? token;
  User? user;

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String t) async => token = t;
  @override
  Future<User?> readUser() async => user;
  @override
  Future<void> saveUser(User u) async => user = u;
  @override
  Future<void> clear() async {
    token = null;
    user = null;
  }
}

http.Response _json(int status, Object body) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json'},
    );

AuthProvider _auth(MemoryTokenStorage storage, http.Client client) {
  final api = ApiClient(tokenStorage: storage, client: client, baseUrl: 'http://test/api');
  return AuthProvider(
    authService: AuthService(api),
    userService: UserService(api),
    storage: storage,
  );
}

Future<void> _afficher(WidgetTester tester, AuthProvider auth) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>.value(
      value: auth,
      // InkRipple : le shader InkSparkle (défaut Android) n'est pas disponible dans flutter test
      child: MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: const LoginScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets('formulaire vide : messages de validation en français', (tester) async {
    final auth = _auth(MemoryTokenStorage(), MockClient((_) async => _json(500, {})));
    await _afficher(tester, auth);

    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text("L'email est obligatoire"), findsOneWidget);
    expect(find.text('Le mot de passe est obligatoire'), findsOneWidget);
  });

  testWidgets('email invalide : message de format', (tester) async {
    final auth = _auth(MemoryTokenStorage(), MockClient((_) async => _json(500, {})));
    await _afficher(tester, auth);

    await tester.enterText(find.byType(TextFormField).first, 'pas-un-email');
    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text("L'email n'est pas valide"), findsOneWidget);
  });

  testWidgets('mauvais identifiants : le message du serveur est affiché, pas de déconnexion globale',
      (tester) async {
    var deconnexions = 0;
    final storage = MemoryTokenStorage();
    final client = MockClient(
      (_) async => _json(401, {'message': 'Email ou mot de passe incorrect'}),
    );
    final api = ApiClient(tokenStorage: storage, client: client, baseUrl: 'http://test/api')
      ..onUnauthorized = () => deconnexions++;
    final auth = AuthProvider(
      authService: AuthService(api),
      userService: UserService(api),
      storage: storage,
    );
    await _afficher(tester, auth);

    await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
    await tester.enterText(find.byType(TextFormField).last, 'motdepasse');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Email ou mot de passe incorrect'), findsOneWidget);
    expect(storage.token, isNull);
    expect(deconnexions, 0); // un 401 sur /auth n'est pas une session expirée
  });

  test('token ajouté en Bearer et 401 sur route protégée = déconnexion automatique', () async {
    final storage = MemoryTokenStorage()..token = 'jeton';
    String? entete;
    final client = MockClient((requete) async {
      entete = requete.headers['Authorization'];
      return _json(401, {'message': 'Session expirée, veuillez vous reconnecter'});
    });
    var expire = false;
    final api = ApiClient(tokenStorage: storage, client: client, baseUrl: 'http://test/api')
      ..onUnauthorized = () => expire = true;

    await expectLater(api.get('/photos'), throwsA(isA<ApiException>()));
    expect(entete, 'Bearer jeton');
    expect(expire, isTrue);
  });
}
