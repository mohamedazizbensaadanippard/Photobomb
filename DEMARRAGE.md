# PhotoBomb! — Démarrage rapide (Sprint 1)

Ce dossier contient tout le code du Sprint 1 :

| Dossier | Contenu |
|---|---|
| `backend/` | API REST Spring Boot 3 (Java 17) + PostgreSQL, authentification JWT |
| `frontend-web/` | Application web React (Vite) |
| `mobile/` | Application mobile Flutter (Android / iOS) |
| `docs/API.md` | Le contrat de l'API (toutes les routes, les erreurs, les variables d'environnement) |

Fonctionnalités du Sprint 1 (web + mobile) : inscription avec validation, connexion (JWT), message d'erreur,
déconnexion, import de photos, galerie par date, description, modification des mots-clés, suppression
(propriétaire seulement), consultation et modification du profil (nom, alias, email, mot de passe, photo).

---

## 0. À installer (une seule fois)

| Outil | Version | Pour |
|---|---|---|
| JDK | 17 ou plus | backend (IntelliJ peut le télécharger : File > Project Structure > SDK > Download JDK) |
| IntelliJ IDEA Community | récente | lancer le backend |
| PostgreSQL + pgAdmin | 14 ou plus | base de données |
| Node.js | 20 LTS ou plus | application web |
| Flutter | **3.50 ou plus** (Dart 3.14) | application mobile — vérifier avec `flutter --version`, sinon `flutter upgrade` |
| Android Studio (ou le SDK Android) | récent | compiler l'application pour un téléphone Android |

> **Important (Windows)** : décompressez le projet dans un chemin **court**, par exemple `C:\dev\photobomb`.
> Un chemin trop long fait échouer la compilation Android (« Filename too long »).

---

## 1. Base de données

1. Ouvrir pgAdmin.
2. Clic droit sur **Databases > Create > Database...**, nom : `photobomb`, puis **Save**.

Les tables (`users`, `photos`, `albums`) sont créées automatiquement au premier lancement du backend.

---

## 2. Backend (API)

1. IntelliJ : **File > Open** > choisir le dossier `backend`. Attendre la fin du téléchargement Maven (barre en bas).
2. Ouvrir `src/main/java/com/photobomb/PhotobombApplication.java`, cliquer sur le triangle vert une première fois.
3. **Run > Edit Configurations... > PhotobombApplication > Environment variables**, coller (avec VOS valeurs) :
   ```
   DB_PASSWORD=mot_de_passe_postgres;JWT_SECRET=une_longue_phrase_secrete_de_32_caracteres_minimum
   ```
   (Optionnel : `DB_URL` et `DB_USERNAME` si votre base n'est pas `localhost:5432` / `postgres`.)
4. Relancer. La console doit afficher `Started PhotobombApplication`.
5. Vérifier dans le navigateur : http://localhost:8080/api/photos doit répondre
   `{"message":"Session expirée, veuillez vous reconnecter"}` → c'est normal, le backend fonctionne
   (la route est protégée par le token).

Si Windows demande d'autoriser Java dans le pare-feu : cocher **réseaux privés ET publics**,
sinon le téléphone ne pourra pas joindre le PC.

**Tests** : clic droit sur `src/test/java` > **Run 'All Tests'** (19 tests, base H2 en mémoire, PostgreSQL non nécessaire).

---

## 3. Application web

Le backend doit être lancé.

```
cd frontend-web
npm install
npm run dev
```

Ouvrir http://localhost:5173 puis cliquer sur **Créer un compte**.

---

## 4. Application mobile sur un téléphone Android

Le téléphone et le PC doivent être sur le **même Wi-Fi** (pas les données mobiles), et le backend doit être lancé.

### a) Trouver l'adresse IP du PC

Dans un terminal : `ipconfig` → ligne **Adresse IPv4** de la carte Wi-Fi, par exemple `192.168.1.20`.
Vérifier depuis le navigateur du **téléphone** : `http://192.168.1.20:8080/api/photos` doit afficher le message JSON.
Si la page ne s'ouvre pas : pare-feu Windows (voir étape 2) ou pas le même Wi-Fi.

### b) Méthode 1 — câble USB (le plus simple pour développer)

1. Sur le téléphone : **Paramètres > À propos du téléphone**, taper 7 fois sur la version (MIUI / HyperOS : « Version de l'OS »)
   pour activer le mode développeur, puis **Options pour les développeurs > Débogage USB** = activé.
2. Brancher le téléphone, accepter l'autorisation sur le téléphone.
3. Dans le dossier `mobile` :
   ```
   flutter pub get
   flutter run --dart-define=API_URL=http://192.168.1.20:8080
   ```
   (remplacer par VOTRE adresse IP)

### c) Méthode 2 — fichier APK à installer

1. Dans le dossier `mobile` :
   ```
   flutter pub get
   flutter build apk --debug --dart-define=API_URL=http://192.168.1.20:8080
   ```
2. Le fichier est créé ici : `mobile\build\app\outputs\flutter-apk\app-debug.apk`.
3. L'envoyer sur le téléphone (Lien avec le mobile > Envoyer des fichiers, câble USB, Google Drive...).
4. Sur le téléphone, ouvrir le fichier, autoriser « Installer des applications inconnues »,
   puis **Installer** (sur Xiaomi : « Installer quand même » après l'analyse de sécurité).

> L'adresse IP est **intégrée dans l'APK**. Si l'IP du PC change (autre Wi-Fi, redémarrage de la box),
> il faut recompiler l'APK avec la nouvelle adresse.

### Émulateur Android (optionnel)

`flutter run` sans `--dart-define` : l'application utilise `http://10.0.2.2:8080` (= le PC vu depuis l'émulateur).

---

## 5. Problèmes fréquents

| Problème | Solution |
|---|---|
| « Impossible de contacter le serveur » (mobile) | Même Wi-Fi ? Bonne IP dans `--dart-define` ? Pare-feu Windows autorise Java ? Backend lancé ? |
| « Filename too long » pendant `flutter build` | Déplacer le projet dans un chemin court (`C:\dev\photobomb`), supprimer `mobile\build`, recommencer |
| `flutter build apk --release` plante dans « lintVitalAnalyzeRelease » | Utiliser un JDK 21 complet (Android Studio en fournit un), ou compiler en `--debug` |
| Erreurs sur `package:material_ui` | Flutter trop ancien : `flutter upgrade` (3.50 minimum) |
| Backend : « password authentication failed » | Mauvais `DB_PASSWORD` dans les variables d'environnement |
| Backend : `JWT_SECRET` | Doit faire 32 caractères minimum. Ne jamais le mettre sur GitHub |
| « Votre session a expiré » | Le token dure 24 h : se reconnecter |

---

## 6. Pour aller plus loin

- `README.md` : organisation du code et règles Git de l'équipe.
- `docs/API.md` : toutes les routes de l'API (à tester avec Postman, en-tête `Authorization: Bearer <token>`).
- `mobile/README.md` : structure de l'application Flutter.
- Jira (backlog et Sprint 1) : https://isgb-team-nr5v7lih.atlassian.net/jira/software/projects/PHOT/boards/2/backlog
