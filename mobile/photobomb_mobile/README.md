# Application mobile (Flutter)

Meme backend que le site web. Ecrans : accueil, connexion, inscription, tableau de bord,
photos, albums, albums partages avec moi, recherche (mot-cle et metadonnees), profil,
commentaires d'une photo.

## Preparer le projet (une seule fois)

Le dossier contient `lib/`, `assets/`, `test/` et `pubspec.yaml`. Les dossiers Android et iOS
se creent avec Flutter :

```
cd mobile/photobomb_mobile
flutter create .
flutter pub get
```

Ensuite, dans `android/app/src/main/AndroidManifest.xml` :
- au-dessus de `<application` : `<uses-permission android:name="android.permission.INTERNET"/>`
- dans la balise `<application ...>` : `android:usesCleartextTraffic="true"` (le backend est en http)

## Adresse du backend

Dans `lib/services/api_service.dart`, la variable `ipOrdinateur` :

| Cas | Valeur |
|---|---|
| Emulateur Android ou Chrome | `null` |
| Telephone branche en USB (avec `adb reverse`) | `'127.0.0.1'` |
| Telephone sur le meme Wi-Fi que l'ordinateur | l'IP de l'ordinateur, ex : `'192.168.1.111'` |

## Lancer sur un telephone avec le cable USB

1. Lancer le backend sur l'ordinateur.
2. Activer le debogage USB sur le telephone et le brancher.
3. Dans un terminal :
   ```
   adb reverse tcp:8080 tcp:8080
   flutter run
   ```
   (refaire `adb reverse` a chaque fois qu'on rebranche le telephone)
