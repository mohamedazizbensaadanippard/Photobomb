/// PhotoDto de l'API.
class Photo {
  const Photo({
    required this.id,
    required this.nomFichier,
    this.description,
    this.motsCles,
    this.datePriseDeVue,
    this.dateUpload,
    this.albumId,
  });

  final int id;
  final String nomFichier;
  final String? description;
  final String? motsCles;
  final String? datePriseDeVue; // AAAA-MM-JJ
  final String? dateUpload; // AAAA-MM-JJThh:mm:ss
  final int? albumId;

  factory Photo.fromJson(Map<String, dynamic> json) => Photo(
        id: (json['id'] as num).toInt(),
        nomFichier: json['nomFichier'] as String,
        description: json['description'] as String?,
        motsCles: json['motsCles'] as String?,
        datePriseDeVue: json['datePriseDeVue'] as String?,
        dateUpload: json['dateUpload'] as String?,
        albumId: (json['albumId'] as num?)?.toInt(),
      );

  /// Date de regroupement : date de prise de vue, sinon date d'upload (AAAA-MM-JJ).
  String get dateGroupe {
    final prise = datePriseDeVue;
    if (prise != null && prise.length >= 10) return prise.substring(0, 10);
    final upload = dateUpload;
    if (upload != null && upload.length >= 10) return upload.substring(0, 10);
    return '';
  }

  /// Mots-clés séparés par des virgules, nettoyés.
  List<String> get listeMotsCles => (motsCles ?? '')
      .split(',')
      .map((m) => m.trim())
      .where((m) => m.isNotEmpty)
      .toList();
}
