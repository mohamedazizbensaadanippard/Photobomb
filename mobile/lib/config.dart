/// Configuration de l'application.
///
/// L'URL du serveur se règle au lancement :
///   flutter run --dart-define=API_URL=http://192.168.1.20:8080
///
/// - Émulateur Android : http://10.0.2.2:8080 (valeur par défaut, 10.0.2.2 = le PC hôte)
/// - Téléphone réel    : `http://IP_DU_PC:8080` (même Wi-Fi que le PC)
const String _apiUrlBrut = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

/// URL du serveur sans "/" final.
String get serverUrl => _apiUrlBrut.endsWith('/')
    ? _apiUrlBrut.substring(0, _apiUrlBrut.length - 1)
    : _apiUrlBrut;

/// Base de l'API REST (voir docs/API.md).
String get apiBaseUrl => '$serverUrl/api';

/// URL publique d'une image : `<serveur>/uploads/<nomFichier>`.
String photoUrl(String nomFichier) => '$serverUrl/uploads/$nomFichier';

/// Taille d'une page de photos demandée à l'API.
const int pageSize = 24;
