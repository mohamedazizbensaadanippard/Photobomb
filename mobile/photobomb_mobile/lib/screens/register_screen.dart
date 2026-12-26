import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/auth_card.dart';
import '../widgets/collage_background.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _aliasController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nomController.dispose();
    _aliasController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ApiService.register(
        nom: _nomController.text.trim(),
        alias: _aliasController.text.trim(),
        email: _emailController.text.trim(),
        motDePasse: _passwordController.text,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Succès'),
          content: const Text('Compte créé, vous pouvez vous connecter'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text('OK'),
            ),
          ],
        ),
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
      body: CollageBackground(
        child: Form(
          key: _formKey,
          child: AuthCard(
            titre: 'Inscription',
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Veuillez indiquer votre nom' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _aliasController,
                decoration: const InputDecoration(labelText: 'Nom d\'utilisateur'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Veuillez choisir un nom d\'utilisateur' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Veuillez indiquer votre email';
                  }
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(v.trim())) {
                    return 'Veuillez introduire un email valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Veuillez introduire votre mot de passe';
                  }
                  if (v.length < 8) {
                    return 'Au moins 8 caractères';
                  }
                  if (!RegExp(r'[A-Z]').hasMatch(v)) {
                    return 'Au moins une majuscule';
                  }
                  if (!RegExp(r'[0-9]').hasMatch(v)) {
                    return 'Au moins un chiffre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirmation'),
                validator: (v) {
                  if (v != _passwordController.text) {
                    return 'Les mots de passe ne sont pas identiques';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _isLoading ? null : _register,
                child: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Créer le compte'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour', style: TextStyle(color: Couleurs.orange)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
