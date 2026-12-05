# API REST - PhotoBomb! (Sprint 1)

URL de base : `http://localhost:8080/api` (émulateur Android : `http://10.0.2.2:8080/api`)
Format : JSON (sauf les uploads en `multipart/form-data`).

C'est le contrat entre le backend, React et Flutter.
Si une route change, prévenir toute l'équipe et mettre ce fichier à jour dans la même Pull Request.

## Authentification (JWT)

- Les routes `/api/auth/**` et les images `/uploads/**` sont publiques.
- **Toutes les autres routes** exigent l'en-tête `Authorization: Bearer <token>`.
- Le token est un JWT signé HS256. `sub` = id de l'utilisateur. Durée de validité : 24 h.
- Il n'y a **jamais** de `userId` dans l'URL ou le body : le serveur prend l'utilisateur depuis le token.
- Déconnexion : côté client uniquement (on supprime le token). L'API est sans état.
- Si une route protégée répond `401`, le client supprime le token et renvoie vers l'écran de connexion.

## Format des erreurs

Toutes les erreurs ont la même forme :

```json
{ "message": "Texte en français, prêt à afficher" }
```

| Code | Quand | Message |
|---|---|---|
| 400 | Champ invalide / requête incorrecte | le message du premier champ invalide (voir Validation) |
| 401 | Login : mauvais identifiants | `Email ou mot de passe incorrect` |
| 401 | Route protégée sans token / token invalide ou expiré | `Session expirée, veuillez vous reconnecter` |
| 403 | La ressource appartient à un autre utilisateur | `Accès refusé` |
| 404 | Ressource inexistante | `Photo introuvable`, `Album introuvable`, ... |
| 409 | Email déjà utilisé | `Cet email est déjà utilisé` |
| 413 | Image trop lourde | `Image trop lourde (10 Mo maximum)` |
| 500 | Erreur inattendue | `Erreur interne du serveur` |

### Validation (côté serveur, identique côté client)

| Champ | Règle | Message |
|---|---|---|
| `nom` | obligatoire, 100 caractères max | `Le nom est obligatoire` |
| `alias` | obligatoire, 50 caractères max | `L'alias est obligatoire` |
| `email` | obligatoire, format email | `L'email est obligatoire` / `L'email n'est pas valide` |
| `motDePasse` | 8 caractères minimum | `Le mot de passe doit contenir au moins 8 caractères` |
| `description` | 255 caractères max | `La description ne doit pas dépasser 255 caractères` |
| `motsCles` | 255 caractères max | `Les mots-clés ne doivent pas dépasser 255 caractères` |

Les emails sont enregistrés en minuscules et sans espaces autour.

## Objets renvoyés

### UserDto
```json
{ "id": 1, "nom": "Test", "alias": "test", "email": "test@mail.com",
  "photoProfil": null, "role": "USER", "dateInscription": "2026-12-01T10:00:00" }
```
`photoProfil` : nom du fichier dans `/uploads` (ou `null`). Le mot de passe n'est **jamais** renvoyé.

### AuthResponse
```json
{ "token": "eyJhbGciOiJIUzI1NiJ9...", "user": { ...UserDto } }
```

### PhotoDto
```json
{ "id": 5, "nomFichier": "3f2a...e1.jpg", "description": "Vacances à Bizerte",
  "motsCles": "plage, été", "datePriseDeVue": "2026-08-15",
  "dateUpload": "2026-11-27T14:30:00", "albumId": null }
```
L'image est servie à `http://localhost:8080/uploads/<nomFichier>` (publique, nom aléatoire).
Le propriétaire n'est pas renvoyé (c'est toujours l'utilisateur connecté).

### PagePhotos
```json
{ "content": [ ...PhotoDto ], "page": 0, "size": 24, "totalElements": 57, "totalPages": 3 }
```

### AlbumDto
```json
{ "id": 3, "nom": "Vacances" }
```

## Routes

### Authentification (publiques)

| Méthode | Route | Body | Réponse |
|---|---|---|---|
| POST | `/auth/register` | `{ nom, alias, email, motDePasse }` | `201` + AuthResponse (l'utilisateur est connecté directement) / `400` / `409` |
| POST | `/auth/login` | `{ email, motDePasse }` | `200` + AuthResponse / `400` / `401` |

Tout autre champ envoyé (`id`, `role`, `photoProfil`...) est ignoré.

### Photos (token obligatoire)

| Méthode | Route | Body | Réponse |
|---|---|---|---|
| GET | `/photos?page=0&size=24` | - | `200` + PagePhotos, plus récentes d'abord. `size` max 100 |
| GET | `/photos/search?mot=plage&page=0&size=24` | - | `200` + PagePhotos (recherche dans la description) |
| GET | `/photos/{id}` | - | `200` + PhotoDto / `403` / `404` |
| POST | `/photos` | multipart (voir ci-dessous) | `201` + PhotoDto / `400` / `413` |
| PUT | `/photos/{id}` | `{ description, motsCles }` | `200` + PhotoDto / `400` / `403` / `404` |
| DELETE | `/photos/{id}` | - | `204` / `403` / `404` (supprime aussi le fichier) |

Upload `POST /photos` en `multipart/form-data` (ne pas fixer le `Content-Type` à la main) :

| Champ | Obligatoire | Exemple |
|---|---|---|
| `fichier` | oui | l'image (jpg, jpeg, png, gif, webp - 10 Mo max) |
| `description` | non | `Vacances à Bizerte` |
| `motsCles` | non | `plage, été` |
| `datePriseDeVue` | non | `2026-08-15` |

### Profil (token obligatoire)

| Méthode | Route | Body | Réponse |
|---|---|---|---|
| GET | `/users/me` | - | `200` + UserDto |
| PUT | `/users/me` | `{ nom, alias, email }` | `200` + AuthResponse (nouveau token) / `400` / `409` |
| PUT | `/users/me/mot-de-passe` | `{ ancienMotDePasse, nouveauMotDePasse }` | `204` / `400` (`L'ancien mot de passe est incorrect` ou règle des 8 caractères) |
| POST | `/users/me/photo-profil` | multipart, champ `fichier` | `200` + UserDto / `400` / `413` |

### Albums (token obligatoire, inchangés à part la sécurité)

| Méthode | Route | Body | Réponse |
|---|---|---|---|
| GET | `/albums` | - | `200` + AlbumDto[] |
| POST | `/albums` | `{ nom }` | `201` + AlbumDto / `400` |
| DELETE | `/albums/{id}` | - | `204` / `403` / `404` (les photos sont gardées) |

## Configuration du backend

Variables d'environnement (ne jamais mettre les vraies valeurs sur GitHub) :

| Variable | Rôle | Défaut |
|---|---|---|
| `DB_URL` | URL JDBC | `jdbc:postgresql://localhost:5432/photobomb` |
| `DB_USERNAME` | utilisateur PostgreSQL | `postgres` |
| `DB_PASSWORD` | mot de passe PostgreSQL | (vide) |
| `JWT_SECRET` | clé de signature, 32 caractères minimum | valeur de développement (à changer) |
