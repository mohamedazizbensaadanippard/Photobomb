# Frontend web (React + Vite)

## Lancer

```
npm install
npm run dev
```
Ouvrir http://localhost:5173 (le backend doit tourner sur le port 8080).

## Organisation

| Dossier | Role |
|---|---|
| `src/api` | Les appels au backend (un fichier par ressource). `client.js` contient l'URL de l'API |
| `src/context` | L'utilisateur connecte (AuthContext) |
| `src/components` | Les petits morceaux reutilisables (Navbar, PhotoCard...) |
| `src/pages` | Une page par ecran (Login, Register, Dashboard, Albums, Profile) |

## Ce qui marche deja

- Inscription (avec validation) et connexion
- Liste des photos groupees par date, recherche, modification, suppression
- Albums : lister, creer, supprimer
- Pages protegees (redirection vers /login si non connecte)

## A faire

- [ ] Upload + vraies images (Sprint 2) : `api/photos.js` et `PhotoCard.jsx`
- [ ] Voir les photos d'un album, ajouter une photo dans un album
- [ ] Modifier le profil (Sprint 4) : `pages/Profile.jsx`
- [ ] JWT (Sprint 1) : rien a changer ici, `api/client.js` envoie deja le token des qu'il existe
- [ ] Pagination, miniatures, page admin

Les mots `TODO` dans le code indiquent ou travailler.
