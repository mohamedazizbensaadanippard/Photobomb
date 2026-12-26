class Photo {
  final int id;
  final String nomFichier;
  final String? description;
  final String? motsCles;
  final int? albumId;
  // metadonnees (Sprint 2)
  final String? dateUpload;      // ex : "2026-12-20T14:05:00"
  final String? datePriseDeVue;  // ex : "2026-12-18" (peut etre vide)
  final String? format;          // jpg, png...
  final int? taille;             // en octets

  Photo({
    required this.id,
    required this.nomFichier,
    this.description,
    this.motsCles,
    this.albumId,
    this.dateUpload,
    this.datePriseDeVue,
    this.format,
    this.taille,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'],
      nomFichier: json['nomFichier'],
      description: json['description'],
      motsCles: json['motsCles'],
      albumId: json['album'] != null ? json['album']['id'] : null,
      dateUpload: json['dateUpload'],
      datePriseDeVue: json['datePriseDeVue'],
      format: json['format'],
      taille: json['taille'],
    );
  }

  String get titre =>
      (description != null && description!.isNotEmpty) ? description! : nomFichier;

  // Date affichee : date de prise de vue si elle existe, sinon date d'ajout (AAAA-MM-JJ)
  String get date {
    if (datePriseDeVue != null && datePriseDeVue!.isNotEmpty) {
      return datePriseDeVue!;
    }
    if (dateUpload != null && dateUpload!.length >= 10) {
      return dateUpload!.substring(0, 10);
    }
    return '';
  }
}
