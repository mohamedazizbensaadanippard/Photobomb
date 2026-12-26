import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/commentaire.dart';
import '../services/api_service.dart';

// Sprint 3 : feuille en bas de l'ecran avec les commentaires d'une photo
class CommentairesSheet extends StatefulWidget {
  final int photoId;
  const CommentairesSheet({super.key, required this.photoId});

  @override
  State<CommentairesSheet> createState() => _CommentairesSheetState();
}

class _CommentairesSheetState extends State<CommentairesSheet> {
  final _formKey = GlobalKey<FormState>();
  final _texteController = TextEditingController();
  List<Commentaire> _commentaires = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCommentaires();
  }

  @override
  void dispose() {
    _texteController.dispose();
    super.dispose();
  }

  // Charge les commentaires de la photo
  Future<void> _loadCommentaires() async {
    try {
      final liste = await ApiService.getComments(widget.photoId);
      if (!mounted) return;
      setState(() {
        _commentaires = liste;
        _isLoading = false;
      });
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

  // Envoie le commentaire ecrit puis recharge la liste
  Future<void> _envoyer() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ApiService.addComment(widget.photoId, _texteController.text.trim());
      _texteController.clear();
      _loadCommentaires();
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Supprime un de mes commentaires
  Future<void> _supprimer(int id) async {
    try {
      await ApiService.deleteComment(id);
      _loadCommentaires();
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      // laisse la place au clavier
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: 420,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text('Commentaires (${_commentaires.length})',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _commentaires.isEmpty
                      ? const Center(child: Text('Pas encore de commentaire.'))
                      : ListView.builder(
                          itemCount: _commentaires.length,
                          itemBuilder: (context, i) {
                            final c = _commentaires[i];
                            return ListTile(
                              title: Text(c.auteurNom,
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text(c.texte),
                              // seul l'auteur peut supprimer son commentaire
                              trailing: c.auteurId == Session.userId
                                  ? IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _supprimer(c.id))
                                  : null,
                            );
                          },
                        ),
            ),
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _texteController,
                        decoration: const InputDecoration(hintText: 'Ajouter un commentaire...'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Écrivez un commentaire';
                          }
                          if (value.length > 500) {
                            return '500 caractères maximum';
                          }
                          return null;
                        },
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.send), onPressed: _envoyer),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
