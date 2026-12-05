import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../models/user.dart';

/// Clé globale : permet d'afficher un message même après un changement d'écran
/// (ex. "Vous êtes déconnecté" juste après le retour à la connexion).
final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Petit message en bas de l'écran (équivalent des toasts du site web).
void notifier(String message, {bool erreur = false}) {
  final messenger = messengerKey.currentState;
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: erreur ? const Color(0xFF8C2E16) : null,
    ));
}

/// Bandeau d'erreur sous un formulaire.
class MessageErreur extends StatelessWidget {
  const MessageErreur(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: couleurs.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(message, style: TextStyle(color: couleurs.onErrorContainer)),
    );
  }
}

/// Bouton plein avec un indicateur pendant l'envoi.
class BoutonChargement extends StatelessWidget {
  const BoutonChargement({
    super.key,
    required this.label,
    required this.onPressed,
    this.chargement = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool chargement;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: chargement ? null : onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: chargement
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : Text(label),
    );
  }
}

/// Photo de profil ronde, ou initiales à défaut.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.user, this.rayon = 18});

  final User user;
  final double rayon;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final photo = user.photoProfil;
    return CircleAvatar(
      radius: rayon,
      backgroundColor: couleurs.primaryContainer,
      foregroundColor: couleurs.onPrimaryContainer,
      backgroundImage: photo == null ? null : CachedNetworkImageProvider(photoUrl(photo)),
      child: photo == null
          ? Text(user.initiales, style: TextStyle(fontSize: rayon * 0.7, fontWeight: FontWeight.w700))
          : null,
    );
  }
}
