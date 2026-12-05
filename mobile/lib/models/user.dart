/// UserDto de l'API.
class User {
  const User({
    required this.id,
    required this.nom,
    required this.alias,
    required this.email,
    this.photoProfil,
    this.role = 'USER',
    this.dateInscription,
  });

  final int id;
  final String nom;
  final String alias;
  final String email;
  final String? photoProfil;
  final String role;
  final String? dateInscription;

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: (json['id'] as num).toInt(),
        nom: json['nom'] as String? ?? '',
        alias: json['alias'] as String? ?? '',
        email: json['email'] as String? ?? '',
        photoProfil: json['photoProfil'] as String?,
        role: json['role'] as String? ?? 'USER',
        dateInscription: json['dateInscription'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'alias': alias,
        'email': email,
        'photoProfil': photoProfil,
        'role': role,
        'dateInscription': dateInscription,
      };

  /// Initiales affichées quand il n'y a pas de photo de profil.
  String get initiales {
    final source = alias.isNotEmpty ? alias : (nom.isNotEmpty ? nom : '?');
    return source.substring(0, source.length < 2 ? source.length : 2).toUpperCase();
  }
}

/// AuthResponse de l'API : { token, user }.
class AuthResponse {
  const AuthResponse({required this.token, required this.user});

  final String token;
  final User user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        token: json['token'] as String,
        user: User.fromJson(json['user'] as Map<String, dynamic>),
      );
}
