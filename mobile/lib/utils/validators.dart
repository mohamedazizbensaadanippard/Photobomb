/// Validateurs de formulaires : mêmes règles et mêmes messages que le backend
/// (voir docs/API.md) et que le front React. Chaque fonction renvoie `null`
/// quand la valeur est valide, sinon le message à afficher.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static const int maxNom = 100;
  static const int maxAlias = 50;
  static const int maxTexte = 255;
  static const int minMotDePasse = 8;

  static String? nom(String? v) =>
      (v ?? '').trim().isEmpty ? 'Le nom est obligatoire' : null;

  static String? alias(String? v) =>
      (v ?? '').trim().isEmpty ? "L'alias est obligatoire" : null;

  static String? email(String? v) {
    final valeur = (v ?? '').trim();
    if (valeur.isEmpty) return "L'email est obligatoire";
    if (!_email.hasMatch(valeur)) return "L'email n'est pas valide";
    return null;
  }

  /// Mot de passe d'un nouveau compte ou nouveau mot de passe (8 caractères minimum).
  static String? motDePasse(String? v) => (v ?? '').length < minMotDePasse
      ? 'Le mot de passe doit contenir au moins 8 caractères'
      : null;

  /// Connexion : on vérifie seulement qu'un mot de passe est saisi.
  static String? motDePasseRequis(String? v) =>
      (v ?? '').isEmpty ? 'Le mot de passe est obligatoire' : null;

  static String? ancienMotDePasse(String? v) =>
      (v ?? '').isEmpty ? "L'ancien mot de passe est obligatoire" : null;

  static String? confirmation(String? v, String motDePasse) =>
      (v ?? '') != motDePasse ? 'Les mots de passe ne sont pas identiques' : null;

  static String? description(String? v) => (v ?? '').trim().length > maxTexte
      ? 'La description ne doit pas dépasser 255 caractères'
      : null;

  static String? motsCles(String? v) => (v ?? '').trim().length > maxTexte
      ? 'Les mots-clés ne doivent pas dépasser 255 caractères'
      : null;
}
