# PhotoBomb!

Projet d'integration 3eme LIG BI - ISG Bizerte, equipe 7.
Application de gestion de photos en ligne, version web et version mobile.

Equipe : Nihed Lasta, Roudayna Laouini, Mohamed Aziz Ben Saada, Moataz Golsem, Rayen Khazri.

Jira : https://isgb-team-nr5v7lih.atlassian.net/jira/software/projects/PHOT/boards/2

## Ou on en est

- [x] Sprint 1 : inscription, connexion, deconnexion, import des photos, galerie, description et mots-cles, suppression, profil
- [x] Sprint 2 : albums, photos par album, tableau de bord, recherche par mot-cle, recherche par metadonnees, jeton JWT
- [x] Sprint 3 : partage d'un album avec d'autres utilisateurs, tags et commentaires sur les photos
- [ ] Plus tard : album public / prive, fil d'actualite, partie administration

## Structure

```
photobomb/
  backend/        Spring Boot (API REST) + PostgreSQL
  frontend-web/   React (Vite)
  mobile/         Flutter (dossier photobomb_mobile)
  docs/           API.md : toutes les routes de l'API
```

## A installer

- Java JDK 17
- IntelliJ IDEA Community
- PostgreSQL + pgAdmin
- Node.js
- Flutter + Android Studio (pour le mobile)
- Postman (pour tester l'API)

## Lancer le backend

1. Dans pgAdmin, creer une base qui s'appelle `photobomb`
   (clic droit sur Databases > Create > Database).
2. Dans `backend/src/main/resources/application.properties`, remplacer
   `METTRE_VOTRE_MOT_DE_PASSE` par votre mot de passe PostgreSQL
   (ne pas le pousser sur GitHub).
3. Dans IntelliJ : File > Open > dossier `backend`, attendre que Maven telecharge les dependances.
4. Lancer `PhotobombApplication.java`. Quand la console affiche `Started PhotobombApplication`,
   les tables sont creees dans pgAdmin.

## Lancer le site web

```
cd frontend-web
npm install
npm run dev
```
Puis ouvrir http://localhost:5173 (le backend doit tourner).

## Lancer le mobile

Voir `mobile/photobomb_mobile/README.md`.

## Tester avec Postman

Inscription : `POST http://localhost:8080/api/auth/register`
```json
{ "nom": "Test", "alias": "test", "email": "test@mail.com", "motDePasse": "Test1234" }
```
Connexion : `POST http://localhost:8080/api/auth/login`
```json
{ "email": "test@mail.com", "motDePasse": "Test1234" }
```
La reponse contient un `token`. Pour les autres routes : onglet Authorization > Bearer Token,
coller le token (sinon le serveur repond 401). Les routes sont dans `docs/API.md`.

## Organisation du backend

| Dossier | Role |
|---|---|
| `model` | Les entites (User, Photo, Album, Commentaire) = les tables |
| `repository` | Les requetes vers la base (Spring Data JPA) |
| `service` | La logique (verifications, enregistrement des fichiers...) |
| `controller` | Les routes de l'API |
| `config` | CORS, dossier uploads, verification du jeton JWT |

Les photos sont enregistrees dans le dossier `backend/uploads/` (pas sur GitHub),
la base garde seulement le nom du fichier.
