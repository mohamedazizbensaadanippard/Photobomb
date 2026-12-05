import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../services/user_service.dart';
import '../utils/image_utils.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

/// US-M16 : voir et modifier son profil, changer le mot de passe et la photo de profil.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formProfil = GlobalKey<FormState>();
  final _formMdp = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: context.read<AuthProvider>().user?.nom ?? '');
  late final _alias = TextEditingController(text: context.read<AuthProvider>().user?.alias ?? '');
  late final _email = TextEditingController(text: context.read<AuthProvider>().user?.email ?? '');
  final _ancien = TextEditingController();
  final _nouveau = TextEditingController();
  final _confirmation = TextEditingController();

  String _erreurPhoto = '';
  String _erreurProfil = '';
  String _erreurMdp = '';
  bool _envoiPhoto = false;
  bool _envoiProfil = false;
  bool _envoiMdp = false;

  @override
  void dispose() {
    for (final c in [_nom, _alias, _email, _ancien, _nouveau, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _changerPhoto() async {
    final auth = context.read<AuthProvider>();
    final service = context.read<UserService>();
    setState(() => _erreurPhoto = '');
    try {
      final fichier = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (fichier == null) return;
      final probleme = validateImage(fichier.name, await fichier.length());
      if (probleme != null) {
        if (mounted) setState(() => _erreurPhoto = probleme);
        return;
      }
      if (mounted) setState(() => _envoiPhoto = true);
      final user = await service.changerPhotoProfil(chemin: fichier.path, nomFichier: fichier.name);
      await auth.mettreAJourUser(user);
      notifier('Photo de profil mise à jour');
    } on ApiException catch (e) {
      if (mounted) setState(() => _erreurPhoto = e.message);
    } on Exception {
      if (mounted) setState(() => _erreurPhoto = "Impossible d'ouvrir la galerie");
    } finally {
      if (mounted) setState(() => _envoiPhoto = false);
    }
  }

  Future<void> _enregistrerProfil() async {
    if (!(_formProfil.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    final service = context.read<UserService>();
    setState(() {
      _erreurProfil = '';
      _envoiProfil = true;
    });
    try {
      // Le serveur renvoie un nouveau token (l'email en fait partie) : on le stocke
      final reponse = await service.modifierProfil(
        nom: _nom.text.trim(),
        alias: _alias.text.trim(),
        email: _email.text.trim(),
      );
      await auth.ouvrirSession(reponse);
      notifier('Profil mis à jour');
    } on ApiException catch (e) {
      if (mounted) setState(() => _erreurProfil = e.message);
    } finally {
      if (mounted) setState(() => _envoiProfil = false);
    }
  }

  Future<void> _enregistrerMotDePasse() async {
    if (!(_formMdp.currentState?.validate() ?? false)) return;
    final service = context.read<UserService>();
    setState(() {
      _erreurMdp = '';
      _envoiMdp = true;
    });
    try {
      await service.changerMotDePasse(_ancien.text, _nouveau.text);
      _ancien.clear();
      _nouveau.clear();
      _confirmation.clear();
      notifier('Mot de passe modifié');
    } on ApiException catch (e) {
      if (mounted) setState(() => _erreurMdp = e.message);
    } finally {
      if (mounted) setState(() => _envoiMdp = false);
    }
  }

  Future<void> _deconnecter() async {
    await context.read<AuthProvider>().logout();
    notifier('Vous êtes déconnecté');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final texte = Theme.of(context).textTheme;
    if (user == null) return const Scaffold(body: SizedBox.shrink());

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: Avatar(user: user, rayon: 48)),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: _envoiPhoto ? null : _changerPhoto,
                icon: _envoiPhoto
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.photo_camera_outlined),
                label: Text(_envoiPhoto ? 'Envoi...' : 'Changer la photo'),
              ),
            ),
            if (_erreurPhoto.isNotEmpty) ...[
              const SizedBox(height: 8),
              MessageErreur(_erreurPhoto),
            ],
            const SizedBox(height: 16),
            Form(
              key: _formProfil,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Mes informations', style: texte.titleLarge),
                  const SizedBox(height: 12),
                  if (_erreurProfil.isNotEmpty) ...[
                    MessageErreur(_erreurProfil),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _nom,
                    maxLength: Validators.maxNom,
                    decoration: const InputDecoration(labelText: 'Nom', counterText: ''),
                    validator: Validators.nom,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _alias,
                    maxLength: Validators.maxAlias,
                    decoration: const InputDecoration(labelText: 'Alias', counterText: ''),
                    validator: Validators.alias,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 16),
                  BoutonChargement(
                    label: 'Enregistrer',
                    chargement: _envoiProfil,
                    onPressed: _enregistrerProfil,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Form(
              key: _formMdp,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Changer le mot de passe', style: texte.titleLarge),
                  const SizedBox(height: 12),
                  if (_erreurMdp.isNotEmpty) ...[
                    MessageErreur(_erreurMdp),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _ancien,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Ancien mot de passe'),
                    validator: Validators.ancienMotDePasse,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nouveau,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Nouveau mot de passe'),
                    validator: Validators.motDePasse,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmation,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Confirmation'),
                    validator: (v) => Validators.confirmation(v, _nouveau.text),
                  ),
                  const SizedBox(height: 16),
                  BoutonChargement(
                    label: 'Changer le mot de passe',
                    chargement: _envoiMdp,
                    onPressed: _enregistrerMotDePasse,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: _deconnecter,
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}
