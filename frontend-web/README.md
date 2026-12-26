# Site web (React + Vite)

## Lancer

```
npm install
npm run dev
```
Ouvrir http://localhost:5173 (le backend doit tourner sur le port 8080).

## Organisation

| Dossier | Role |
|---|---|
| `src/api` | Les appels au backend, un fichier par partie (auth, photos, albums, users, commentaires). `client.js` ajoute le jeton a chaque appel |
| `src/context` | L'utilisateur connecte (AuthContext) et les petits messages (ToastContext) |
| `src/components` | Les composants reutilises (Shell = menu + barre du haut, PhotoCard, PhotoViewer, Tags, Commentaires...) |
| `src/pages` | Une page par ecran |

## Les pages

| Page | Route |
|---|---|
| Accueil | `/` |
| Connexion / Inscription | `/login`, `/register` |
| Tableau de bord | `/dashboard` |
| Toutes les photos | `/photos` (avec `?q=mot` pour une recherche) |
| Albums et un album | `/albums`, `/albums/:id` |
| Albums partages avec moi | `/partages` |
| Recherche avancee (metadonnees) | `/recherche` |
| Profil | `/profil` |

Les pages sauf l'accueil, la connexion et l'inscription demandent d'etre connecte.
