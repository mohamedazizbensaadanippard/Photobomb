import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/fond_aurore.dart';

// Mon profil : photo, informations et mot de passe
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _formKeyMdp = GlobalKey<FormState>();
  final _nomController = TextEditingController(text: Session.nom);
  final _aliasController = TextEditingController(text: Session.alias);
  final _emailController = TextEditingController(text: Session.email);
  final _bioController = TextEditingController(text: Session.bio);
  final _ancienController = TextEditingController();
  final _nouveauController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nomController.dispose();
    _aliasController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    _ancienController.dispose();
    _nouveauController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Erreur'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _changerPhoto() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2048, imageQuality: 85);
    if (image == null) return;
    try {
      await ApiService.uploadPhotoProfil(image);
      if (!mounted) return;
      setState(() {}); // on reaffiche la nouvelle photo
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo de profil mise à jour')),
      );
    } on SocketException {
      if (!mounted) return;
      _showErrorDialog('Serveur injoignable');
    } on TimeoutException {
      if (!mounted) return;
      _showErrorDialog('Le serveur met trop de temps à répondre');
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ApiService.updateProfil(_nomController.text.trim(), _aliasController.text.trim(),
          _emailController.text.trim(), _bioController.text.trim());
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil enregistré')),
      );
    } on SocketException {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog('Serveur injoignable');
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog('Le serveur met trop de temps à répondre');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _changerMotDePasse() async {
    if (!_formKeyMdp.currentState!.validate()) return;

    try {
      await ApiService.changePassword(_ancienController.text, _nouveauController.text);
      _ancienController.clear();
      _nouveauController.clear();
      _confirmController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mot de passe modifié')),
      );
    } on SocketException {
      if (!mounted) return;
      _showErrorDialog('Serveur injoignable');
    } on TimeoutException {
      if (!mounted) return;
      _showErrorDialog('Le serveur met trop de temps à répondre');
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Photo ronde, ou les initiales s'il n'y a pas de photo
  Widget _photo() {
    final initiales = (Session.alias.isNotEmpty ? Session.alias : Session.nom);
    return GestureDetector(
      onTap: _changerPhoto,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 56,
            backgroundColor: Couleurs.turquoise,
            backgroundImage: Session.photoProfil != null
                ? NetworkImage(ApiService.imageUrl(Session.photoProfil!))
                : null,
            child: Session.photoProfil == null
                ? Text(
                    initiales.length >= 2 ? initiales.substring(0, 2).toUpperCase() : initiales.toUpperCase(),
                    style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.w600))
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Couleurs.orange,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _carte(String titre, List<Widget> champs) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Couleurs.bord),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titre, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...champs,
        ],
      ),
    );
  }

  Widget _champ(TextEditingController c, String label,
      {bool cache = false, int lignes = 1, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: c,
        obscureText: cache,
        maxLines: lignes,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: FondAurore(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: _photo()),
            const SizedBox(height: 8),
            Center(
              child: Text(Session.alias.isNotEmpty ? Session.alias : Session.nom,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
            Center(child: Text(Session.email, style: const TextStyle(color: Couleurs.texteDoux))),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: _carte('Informations', [
                _champ(_nomController, 'Nom',
                    validator: (v) => v == null || v.trim().isEmpty ? 'Veuillez indiquer votre nom' : null),
                _champ(_aliasController, 'Nom d\'utilisateur',
                    validator: (v) => v == null || v.trim().isEmpty ? 'Veuillez choisir un nom d\'utilisateur' : null),
                _champ(_emailController, 'Email', validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Veuillez indiquer votre email';
                  }
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(v.trim())) {
                    return 'Veuillez introduire un email valide';
                  }
                  return null;
                }),
                _champ(_bioController, 'Bio', lignes: 3),
                FilledButton(
                  onPressed: _isLoading ? null : _enregistrer,
                  child: const Text('Enregistrer'),
                ),
              ]),
            ),
            Form(
              key: _formKeyMdp,
              child: _carte('Mot de passe', [
                _champ(_ancienController, 'Ancien mot de passe', cache: true,
                    validator: (v) => v == null || v.isEmpty ? 'Veuillez introduire votre mot de passe actuel' : null),
                _champ(_nouveauController, 'Nouveau mot de passe', cache: true, validator: (v) {
                  if (v == null || v.length < 8) {
                    return 'Au moins 8 caractères';
                  }
                  if (!RegExp(r'[A-Z]').hasMatch(v)) {
                    return 'Au moins une majuscule';
                  }
                  if (!RegExp(r'[0-9]').hasMatch(v)) {
                    return 'Au moins un chiffre';
                  }
                  return null;
                }),
                _champ(_confirmController, 'Confirmation', cache: true,
                    validator: (v) => v != _nouveauController.text ? 'Les mots de passe ne sont pas identiques' : null),
                OutlinedButton(onPressed: _changerMotDePasse, child: const Text('Changer le mot de passe')),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
