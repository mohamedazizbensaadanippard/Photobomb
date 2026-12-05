# PhotoBomb!

Projet d'integration 3eme LIG BI - ISG Bizerte.
Application de gestion de photos (web + mobile).

**Pour installer et lancer le projet : lire [DEMARRAGE.md](DEMARRAGE.md).**

## Structure du projet

```
photobomb/
  backend/        Spring Boot (API REST) + PostgreSQL
  frontend-web/   React
  mobile/         Flutter
  docs/           Documents du projet (API, diagrammes...)
```

## Ce qu'il faut avoir installe

- Java JDK 17 ou plus
- IntelliJ IDEA Community
- PostgreSQL + pgAdmin
- Node.js (pour React)
- Git
- Postman (pour tester l'API)

## Lancer le backend

1. Ouvrir pgAdmin et creer une base de donnees qui s'appelle `photobomb`
   (clic droit sur Databases > Create > Database).
2. Donner le mot de passe PostgreSQL au backend par une variable d'environnement
   (jamais dans un fichier envoye sur GitHub). Dans IntelliJ : Run > Edit Configurations >
   PhotobombApplication > Environment variables :
   `DB_PASSWORD=votre_mot_de_passe;JWT_SECRET=une_longue_phrase_secrete_de_32_caracteres_minimum`
   (voir la liste complete a la fin de `docs/API.md`).
3. Dans IntelliJ : File > Open > choisir le dossier `backend`.
   Attendre que Maven telecharge les dependances (barre en bas, ca peut durer quelques minutes).
4. Ouvrir `PhotobombApplication.java` et cliquer sur le triangle vert (Run).
5. Si tout va bien, la console affiche `Started PhotobombApplication`
   et les tables `users`, `albums`, `photos` sont creees dans pgAdmin.

## Lancer le frontend web

```
cd frontend-web
npm install
npm run dev
```
Puis ouvrir http://localhost:5173 (le backend doit etre lance).

## Lancer les tests du backend

Dans IntelliJ : clic droit sur `src/test/java` > Run 'All Tests' (base H2 en memoire, PostgreSQL n'est pas necessaire).

## Tester avec Postman

Inscription : `POST http://localhost:8080/api/auth/register`
```json
{ "nom": "Test", "alias": "test", "email": "test@mail.com", "motDePasse": "12345678" }
```
Connexion : `POST http://localhost:8080/api/auth/login`
```json
{ "email": "test@mail.com", "motDePasse": "12345678" }
```
Les deux renvoient `{ "token": "...", "user": {...} }`. Pour les autres routes, ajouter l'en-tete
`Authorization: Bearer <token>` (onglet Authorization > Bearer Token dans Postman).
Toutes les routes sont dans `docs/API.md`.

## Etat actuel - Sprint 1 (Jira : PHOT Sprint 1)

Authentification
- [x] Inscription + validation (client et serveur), connexion avec token JWT, message d'erreur, deconnexion
- [x] Toutes les routes protegees par le token (plus de `userId` dans l'URL)

Gestion des photos
- [x] Upload (glisser-deposer, plusieurs photos), galerie par date avec pagination
- [x] Description, modification des mots-cles, suppression (proprietaire seulement)

Gestion du profil
- [x] Consulter / modifier nom, alias, email, mot de passe, photo de profil

Mobile (Flutter)
- [x] Memes fonctionnalites que le web pour le Sprint 1 (voir `mobile/README.md`)

Sprints suivants : albums (classer les photos), recherche avancee et metadonnees, aspect social.

## Organisation du code (backend)

| Dossier | Role |
|---|---|
| `model` | Les classes liees aux tables (User, Photo, Album) |
| `repository` | Acces a la base de donnees |
| `service` | La logique (verifications, regles) |
| `controller` | Les routes de l'API (ce que React et Flutter appellent) |
| `dto` | Les objets envoyes / recus par l'API (jamais les entites directement) |
| `security` | Token JWT, filtre et configuration Spring Security (CORS compris) |
| `exception` | Les erreurs metier (404, 403, 409) |
| `config` | Gestion des erreurs, dossier des uploads |

## Travailler avec Git

- Ne jamais travailler directement sur `main`.
- Une branche par tache, par exemple `feature/auth` ou `feature/upload-photos`.
- Avant de commencer : `git pull`.
- Petits commits avec un message clair (`ajout de la recherche par mot-cle`).
- Quand une tache est finie : Pull Request sur GitHub, un autre membre relit.

## Repartition (a remplir)

| Membre | Tache |
|---|---|
|  |  |
