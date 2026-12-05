import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

/// US-M01 / US-M02 : inscription (nom, alias, email, mot de passe, confirmation).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _alias = TextEditingController();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  final _confirmation = TextEditingController();
  String _erreur = '';
  bool _envoi = false;

  @override
  void dispose() {
    _nom.dispose();
    _alias.dispose();
    _email.dispose();
    _motDePasse.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    setState(() {
      _erreur = '';
      _envoi = true;
    });
    try {
      // La confirmation n'est pas envoyée au serveur
      await auth.register(
        nom: _nom.text,
        alias: _alias.text,
        email: _email.text,
        motDePasse: _motDePasse.text,
      );
      notifier('Compte créé, bienvenue !');
      navigator.popUntil((r) => r.isFirst); // l'utilisateur est connecté : on arrive sur la galerie
    } on ApiException catch (e) {
      if (mounted) setState(() => _erreur = e.message);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_erreur.isNotEmpty) ...[
                      MessageErreur(_erreur),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _nom,
                      maxLength: Validators.maxNom,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Nom', counterText: ''),
                      validator: Validators.nom,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _alias,
                      maxLength: Validators.maxAlias,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Alias', counterText: ''),
                      validator: Validators.alias,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _motDePasse,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Mot de passe'),
                      validator: Validators.motDePasse,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmation,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _envoyer(),
                      decoration: const InputDecoration(labelText: 'Confirmation'),
                      validator: (v) => Validators.confirmation(v, _motDePasse.text),
                    ),
                    const SizedBox(height: 20),
                    BoutonChargement(label: 'Créer le compte', chargement: _envoi, onPressed: _envoyer),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Déjà inscrit ?'),
                        TextButton(
                          onPressed: _envoi ? null : () => Navigator.of(context).pop(),
                          child: const Text('Se connecter'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
