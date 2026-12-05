import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

/// US-M03 / US-M04 : connexion et message d'erreur si les identifiants sont faux.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  String _erreur = '';
  bool _envoi = false;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    setState(() {
      _erreur = '';
      _envoi = true;
    });
    try {
      await auth.login(_email.text, _motDePasse.text);
      notifier('Bienvenue !');
    } on ApiException catch (e) {
      if (mounted) setState(() => _erreur = e.message); // l'email tapé est conservé
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expiree = context.select<AuthProvider, bool>((a) => a.sessionExpiree);
    final titre = Theme.of(context).textTheme;
    return Scaffold(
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
                    Text(
                      'PhotoBomb!',
                      textAlign: TextAlign.center,
                      style: titre.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Connexion', style: titre.titleLarge),
                    const SizedBox(height: 16),
                    if (expiree && _erreur.isEmpty) ...[
                      const MessageErreur('Votre session a expiré, veuillez vous reconnecter.'),
                      const SizedBox(height: 12),
                    ],
                    if (_erreur.isNotEmpty) ...[
                      MessageErreur(_erreur),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _motDePasse,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _envoyer(),
                      decoration: const InputDecoration(labelText: 'Mot de passe'),
                      validator: Validators.motDePasseRequis,
                    ),
                    const SizedBox(height: 20),
                    BoutonChargement(label: 'Se connecter', chargement: _envoi, onPressed: _envoyer),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Pas de compte ?'),
                        TextButton(
                          onPressed: _envoi
                              ? null
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
                                  ),
                          child: const Text('Créer un compte'),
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
