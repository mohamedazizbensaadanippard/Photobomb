import 'package:http_parser/http_parser.dart';

/// Taille maximale d'une image : 10 Mo (comme le backend).
const int maxImageBytes = 10 * 1024 * 1024;

const Map<String, String> _typesParExtension = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'gif': 'image/gif',
  'webp': 'image/webp',
};

String _extension(String nomFichier) {
  final i = nomFichier.lastIndexOf('.');
  return i < 0 ? '' : nomFichier.substring(i + 1).toLowerCase();
}

/// Type MIME déduit de l'extension, ou `null` si le format n'est pas accepté.
String? mimeFromFilename(String nomFichier) => _typesParExtension[_extension(nomFichier)];

/// ContentType de la partie multipart (le backend refuse tout ce qui n'est pas image/*).
MediaType? mediaTypeFromFilename(String nomFichier) {
  final mime = mimeFromFilename(nomFichier);
  return mime == null ? null : MediaType.parse(mime);
}

/// Vérifie format et taille. Renvoie le message d'erreur, ou `null` si l'image est valide.
String? validateImage(String nomFichier, int tailleOctets) {
  if (mimeFromFilename(nomFichier) == null) {
    return '$nomFichier : format non pris en charge (jpg, png, gif, webp)';
  }
  if (tailleOctets > maxImageBytes) {
    return '$nomFichier : image trop lourde (10 Mo maximum)';
  }
  return null;
}
