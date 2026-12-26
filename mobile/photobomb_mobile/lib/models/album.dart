// Une personne avec qui un album est partage (Sprint 3)
class Invite {
  final int id;
  final String nom;
  final String email;

  Invite({required this.id, required this.nom, required this.email});

  factory Invite.fromJson(Map<String, dynamic> json) {
    String nom = json['alias'] ?? '';
    if (nom.isEmpty) {
      nom = json['nom'] ?? '';
    }
    return Invite(id: json['id'], nom: nom, email: json['email'] ?? '');
  }
}

class Album {
  final int id;
  final String nom;
  final int photoCount;
  final String? couverture; // nom du fichier de la couverture (ou null)
  final bool couverturePerso; // true si choisie par l'utilisateur
  final List<String> apercu; // quelques photos de l'album (pour la pellicule)
  // Sprint 3 : proprietaire et partage
  final int? proprietaireId;
  final String proprietaireNom;
  final List<Invite> partageAvec;

  Album({
    required this.id,
    required this.nom,
    this.photoCount = 0,
    this.couverture,
    this.couverturePerso = false,
    this.apercu = const [],
    this.proprietaireId,
    this.proprietaireNom = '',
    this.partageAvec = const [],
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    final proprietaire = json['proprietaire'];
    String nomProprietaire = '';
    if (proprietaire != null) {
      nomProprietaire = proprietaire['alias'] ?? '';
      if (nomProprietaire.isEmpty) {
        nomProprietaire = proprietaire['nom'] ?? '';
      }
    }
    return Album(
      id: json['id'],
      nom: json['nom'],
      photoCount: json['photoCount'] ?? 0,
      couverture: json['couverture'],
      couverturePerso: json['couverturePerso'] ?? false,
      apercu: (json['apercu'] as List? ?? []).map((e) => e.toString()).toList(),
      proprietaireId: proprietaire != null ? proprietaire['id'] : null,
      proprietaireNom: nomProprietaire,
      partageAvec: (json['partageAvec'] as List? ?? []).map((e) => Invite.fromJson(e)).toList(),
    );
  }
}
