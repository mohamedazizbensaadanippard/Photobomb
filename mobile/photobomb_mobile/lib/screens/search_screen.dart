import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/photo_grid.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  List<Photo> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final mot = _searchController.text.trim();
    if (mot.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final photos = await ApiService.searchPhotos(mot);
      setState(() {
        _results = photos;
        _hasSearched = true;
      });
    } on SocketException {
      if (mounted) _showErrorDialog('Serveur injoignable');
    } on TimeoutException {
      if (mounted) _showErrorDialog('Le serveur met trop de temps à répondre');
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              labelText: 'Description ou mot-clé',
              suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
            ),
          ),
        ),
        // Sprint 2 : recherche par date et par format
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/metadonnees'),
            icon: const Icon(Icons.tune),
            label: const Text('Recherche avancée'),
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _hasSearched && _results.isEmpty
                  ? Center(child: Text('Aucune photo ne correspond à "${_searchController.text.trim()}".'))
                  : PhotoGrid(photos: _results, heroPrefix: 'search', onChange: _search),
        ),
      ],
    );
  }
}
