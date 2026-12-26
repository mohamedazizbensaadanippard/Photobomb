import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../services/api_service.dart';
import '../widgets/fond_aurore.dart';
import '../widgets/photo_grid.dart';

// Recherche par metadonnees : une periode et un format de fichier
class MetadonneesScreen extends StatefulWidget {
  const MetadonneesScreen({super.key});

  @override
  State<MetadonneesScreen> createState() => _MetadonneesScreenState();
}

class _MetadonneesScreenState extends State<MetadonneesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateDebutController = TextEditingController();
  final _dateFinController = TextEditingController();
  String _format = ''; // '' = tous les formats
  List<Photo> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _dateDebutController.dispose();
    _dateFinController.dispose();
    super.dispose();
  }

  // Ouvre le calendrier et ecrit la date choisie (AAAA-MM-JJ) dans le champ
  Future<void> _choisirDate(TextEditingController controller) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    setState(() {
      controller.text = date.toString().substring(0, 10);
    });
  }

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final photos = await ApiService.searchByMetadata(
        _dateDebutController.text,
        _dateFinController.text,
        _format,
      );
      if (!mounted) return;
      setState(() {
        _results = photos;
        _hasSearched = true;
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
    return Scaffold(
      appBar: AppBar(title: const Text('Recherche avancée')),
      body: FondAurore(
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dateDebutController,
                            readOnly: true,
                            onTap: () => _choisirDate(_dateDebutController),
                            decoration: const InputDecoration(
                                labelText: 'Du', suffixIcon: Icon(Icons.calendar_today)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _dateFinController,
                            readOnly: true,
                            onTap: () => _choisirDate(_dateFinController),
                            decoration: const InputDecoration(
                                labelText: 'Au', suffixIcon: Icon(Icons.calendar_today)),
                            validator: (value) {
                              final debut = _dateDebutController.text;
                              if (value != null &&
                                  value.isNotEmpty &&
                                  debut.isNotEmpty &&
                                  debut.compareTo(value) > 0) {
                                return 'Doit être après "Du"';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _format,
                      decoration: const InputDecoration(labelText: 'Format'),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('Tous')),
                        DropdownMenuItem(value: 'jpg', child: Text('JPG')),
                        DropdownMenuItem(value: 'jpeg', child: Text('JPEG')),
                        DropdownMenuItem(value: 'png', child: Text('PNG')),
                        DropdownMenuItem(value: 'gif', child: Text('GIF')),
                        DropdownMenuItem(value: 'webp', child: Text('WEBP')),
                      ],
                      onChanged: (value) => setState(() => _format = value ?? ''),
                      validator: (value) {
                        if (_dateDebutController.text.isEmpty &&
                            _dateFinController.text.isEmpty &&
                            (value == null || value.isEmpty)) {
                          return 'Choisissez au moins une date ou un format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isLoading ? null : _search,
                        child: const Text('Rechercher'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _hasSearched && _results.isEmpty
                      ? const Center(child: Text('Aucune photo ne correspond à ces critères.'))
                      : PhotoGrid(photos: _results, heroPrefix: 'meta', onChange: _search),
            ),
          ],
        ),
      ),
    );
  }
}
