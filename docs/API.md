# API REST - PhotoBomb!

URL de base : `http://localhost:8080/api`
Format des donnees : JSON

C'est le contrat entre le backend, React et Flutter.
Si une route change, le dire a toute l'equipe et mettre ce fichier a jour.

## Authentification

| Methode | Route | Body | Reponse |
|---|---|---|---|
| POST | `/auth/register` | `{ nom, alias, email, motDePasse }` | 201 + l'utilisateur / 400 + `{ message }` |
| POST | `/auth/login` | `{ email, motDePasse }` | 200 + l'utilisateur et un `token` / 401 + `{ message }` |

Sprint 2 (JWT) : la reponse du login contient un `token`. Toutes les autres routes
(`/photos`, `/albums`) l'exigent dans l'en-tete `Authorization: Bearer <token>`,
sinon le serveur repond **401** `{ "message": "Token manquant ou invalide" }`.
Le token expire apres 24 h (`photobomb.jwt.heures`). Les routes `/auth/**` restent libres.

## Photos

| Methode | Route | Role |
|---|---|---|
| GET | `/photos?userId=1` | Lister les photos d'un utilisateur (les plus recentes d'abord) |
| GET | `/photos/search?userId=1&mot=plage` | Chercher dans la description **et** les mots-cles (mot vide = toutes les photos) |
| GET | `/photos/metadonnees?userId=1&dateDebut=2026-12-01&dateFin=2026-12-31&format=jpg` | Recherche par metadonnees : periode (date de la photo) et format. Les 3 filtres sont facultatifs. Chaque photo renvoie aussi `format` et `taille` (octets) |
| GET | `/photos/{id}` | Une photo |
| PUT | `/photos/{id}` | Modifier `{ description, motsCles }` |
| PUT | `/photos/{id}/album` | Mettre dans un album `{ "albumId": 3 }`, ou `{ "albumId": null }` pour l'enlever |
| DELETE | `/photos/{id}` | Supprimer |
| POST | `/photos?userId=1` | Upload d'une image : `multipart/form-data` avec `file` (+ `description`, `motsCles` facultatifs). 201 + la photo |

## Albums

| Methode | Route | Role |
|---|---|---|
| GET | `/albums?userId=1` | Lister les albums ; chaque album contient aussi `photoCount`, `couverture` (couverture choisie, sinon la photo la plus recente, ou `null`), `couverturePerso` (true si choisie) et `apercu` (noms de fichiers des 8 photos les plus recentes, pour la pellicule) |
| POST | `/albums?userId=1` | Creer `{ nom }` |
| PUT | `/albums/{id}` | Renommer `{ "nom": "Vacances" }` |
| POST | `/albums/{id}/cover` | Choisir une couverture : `multipart/form-data` avec `file`. L'album renvoie `couverturePerso: true` |
| DELETE | `/albums/{id}/cover` | Revenir a la couverture automatique (photo la plus recente) |
| GET | `/albums/{id}/photos` | Photos d'un album (meme format que `GET /photos`) |
| DELETE | `/albums/{id}` | Supprimer (les photos sont gardees) |

## Exemple de reponse (photo)

```json
{
  "id": 5,
  "nomFichier": "plage.jpg",
  "description": "Vacances a Bizerte",
  "motsCles": "plage, ete",
  "datePriseDeVue": "2026-08-15",
  "dateUpload": "2026-11-27T14:30:00",
  "proprietaire": { "id": 1, "nom": "Test", "alias": "test", "email": "test@mail.com", "role": "USER" },
  "album": null
}
```

## A ajouter plus tard

- Profil : consulter / modifier
- Administration : comptes, moderation, statistiques

## Profil (`/users`)

Chaque utilisateur ne peut modifier que son propre profil (l'id de l'URL doit etre celui du token, sinon **403**).

| Methode | Route | Role |
|---|---|---|
| GET | `/users/{id}` | Voir un profil |
| PUT | `/users/{id}` | Modifier `{ nom, alias, email, bio }` |
| PUT | `/users/{id}/password` | Changer le mot de passe `{ ancien, nouveau }` |
| POST | `/users/{id}/photo` | Photo de profil : `multipart/form-data` avec `file` |

La reponse du login contient aussi `bio` et `photoProfil` (nom du fichier dans `uploads/`, ou `null`).

## Sprint 3 : partage d'un album et commentaires

L'utilisateur connecte est lu dans le jeton JWT (pas besoin de `userId` dans l'URL).

| Methode | Route | Role |
|---|---|---|
| POST | `/photos?userId=1&albumId=3` | Upload directement dans l'album 3 (`albumId` facultatif) |
| GET | `/albums/{id}` | Un album avec `proprietaire` et `partageAvec` (proprietaire ou invite, sinon **403**) |
| GET | `/albums/partages` | Les albums partages avec moi |
| POST | `/albums/{id}/partager` | Partager `{ email }` (proprietaire seulement) |
| DELETE | `/albums/{id}/partager/{inviteId}` | Retirer le partage avec cet utilisateur |
| GET | `/albums/{id}/photos` | Photos d'un album : maintenant reserve au proprietaire et aux invites (**403** sinon) |
| GET | `/photos/{id}/commentaires` | Commentaires d'une photo (du plus ancien au plus recent) |
| POST | `/photos/{id}/commentaires` | Ajouter `{ texte }` (500 caracteres max) |
| DELETE | `/commentaires/{id}` | Supprimer un commentaire (auteur seulement, **403** sinon) |

Les tags sont les mots-cles de la photo (`motsCles`, separes par des virgules), affiches `#plage #ete`. Un clic sur un tag lance la recherche.
