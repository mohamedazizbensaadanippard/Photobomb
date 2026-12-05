# PhotoBomb! - application mobile (Flutter)

Application Android / iOS de gestion de photos. Elle utilise l'API REST décrite dans `docs/API.md` (le backend Spring Boot doit être lancé).

## Prérequis

- Flutter (Dart 3.14 ou plus récent)
- Le backend lancé sur le port 8080
- Un émulateur Android, un iPhone / simulateur iOS ou un téléphone réel

## Lancer l'application

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:8080
```

`API_URL` est l'adresse du serveur **sans** `/api` (valeur par défaut : `http://10.0.2.2:8080`).

| Cas | Valeur de `API_URL` |
|---|---|
| Émulateur Android | `http://10.0.2.2:8080` (10.0.2.2 = le PC qui héberge l'émulateur) |
| Simulateur iOS | `http://localhost:8080` |
| Téléphone réel | `http://<IP du PC>:8080` (même réseau Wi-Fi que le PC, ex. `http://192.168.1.20:8080`) |

Pour un téléphone réel : trouver l'IP du PC (`ipconfig` sous Windows), vérifier que le pare-feu autorise le port 8080, et vérifier que le backend écoute bien sur toutes les interfaces.

> Le trafic HTTP en clair est autorisé uniquement pour le développement (`usesCleartextTraffic` dans `AndroidManifest.xml`, `NSAllowsArbitraryLoads` dans `Info.plist`). **À retirer en production** en passant le backend en HTTPS.

## Vérifications

```bash
flutter analyze
flutter test
```

Les tests ne dépendent ni du réseau ni du stockage sécurisé : validateurs, `fromJson` des modèles, écran de connexion (messages de validation en français, mauvais identifiants), en-tête `Authorization: Bearer` et déconnexion automatique sur un 401.

## Structure (`lib/`)

| Dossier / fichier | Rôle |
|---|---|
| `main.dart` | Démarrage, thème Material 3 (couleur `#a8391d`), câblage des services, `AuthGate` (connexion ou galerie) |
| `config.dart` | URL du serveur (`--dart-define=API_URL`), URL des images |
| `models/` | `User`, `AuthResponse`, `Photo`, `PagePhotos` (`fromJson`) |
| `services/` | `ApiClient` (Bearer, erreurs `{message}`, 401 = déconnexion), `AuthService`, `PhotoService`, `UserService`, `TokenStorage` (flutter_secure_storage) |
| `providers/` | `AuthProvider` (session), `PhotosProvider` (liste paginée) avec `provider` |
| `screens/` | connexion, inscription, galerie, détail photo, import, profil |
| `widgets/` | messages (toasts), bouton de chargement, avatar |
| `utils/` | validateurs (mêmes messages que le backend et le site web), règles sur les images |

## Stories du Sprint 1 couvertes

| Story | Contenu |
|---|---|
| US-M01 | Inscription : nom, alias, email, mot de passe, confirmation |
| US-M02 | Validation : tout obligatoire, format de l'email, mot de passe de 8 caractères minimum, confirmation identique |
| US-M03 | Connexion avec JWT : token dans `flutter_secure_storage`, envoyé en `Authorization: Bearer`, session conservée au redémarrage |
| US-M04 | Message d'erreur si les identifiants sont faux |
| US-M05 | Déconnexion : token supprimé, retour à la connexion, pile de navigation vidée ; tout 401 sur une route protégée déconnecte automatiquement |
| US-M06 | Import depuis la galerie ou l'appareil photo (`image_picker`), description et mots-clés facultatifs, upload multipart avec barre de progression, erreurs claires (jpg, png, gif, webp, 10 Mo max) |
| US-M07 | Galerie en grille groupée par date, scroll infini (pagination de l'API), tirer pour rafraîchir, toucher une photo = plein écran (zoom) |
| US-M08 | Description affichée sur la photo |
| US-M09 | Modification de la description et des mots-clés |
| US-M10 | Suppression avec boîte de dialogue de confirmation |
| US-M16 | Profil : voir et modifier nom, alias, email (le nouveau token est enregistré), changer le mot de passe, changer la photo de profil |

Hors périmètre du Sprint 1 : albums, recherche, fonctions sociales.
