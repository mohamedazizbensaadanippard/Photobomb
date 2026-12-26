// Sprint 3 : un commentaire sur une photo
class Commentaire {
  final int id;
  final String texte;
  final String date; // ex : "2026-12-21T10:30:00"
  final int auteurId;
  final String auteurNom;

  Commentaire({
    required this.id,
    required this.texte,
    required this.date,
    required this.auteurId,
    required this.auteurNom,
  });

  factory Commentaire.fromJson(Map<String, dynamic> json) {
    final auteur = json['auteur'];
    String nom = auteur['alias'] ?? '';
    if (nom.isEmpty) {
      nom = auteur['nom'] ?? '';
    }
    return Commentaire(
      id: json['id'],
      texte: json['texte'] ?? '',
      date: json['dateCommentaire'] ?? '',
      auteurId: auteur['id'],
      auteurNom: nom,
    );
  }
}
