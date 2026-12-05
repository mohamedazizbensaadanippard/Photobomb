import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/photos_provider.dart';
import '../services/api_client.dart';
import '../services/photo_service.dart';
import '../utils/image_utils.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

class _Choix {
  _Choix(this.fichier, this.date);

  final XFile fichier;
  final DateTime date; // date de modification du fichier = date de prise de vue
}

/// US-M06 : importer des photos (galerie ou appareil photo) avec description et mots-clés.
class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _description = TextEditingController();
  final _motsCles = TextEditingController();
  final List<_Choix> _choix = [];
  String _erreur = '';
  bool _envoi = false;
  double _progression = 0;
  int _courant = 0; // numéro de la photo en cours d'envoi (à partir de 1)
  int _nombre = 0;

  @override
  void dispose() {
    _description.dispose();
    _motsCles.dispose();
    super.dispose();
  }

  Future<void> _ajouter(List<XFile> fichiers) async {
    var refus = '';
    final valides = <_Choix>[];
    for (final f in fichiers) {
      final probleme = validateImage(f.name, await f.length());
      if (probleme != null) {
        refus = probleme;
      } else {
        valides.add(_Choix(f, await f.lastModified()));
      }
    }
    if (!mounted) return;
    setState(() {
      _erreur = refus;
      _choix.addAll(valides);
    });
  }

  Future<void> _depuisGalerie() async {
    try {
      await _ajouter(await _picker.pickMultiImage());
    } on Exception {
      if (mounted) setState(() => _erreur = "Impossible d'ouvrir la galerie");
    }
  }

  Future<void> _depuisCamera() async {
    try {
      final photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) await _ajouter([photo]);
    } on Exception {
      if (mounted) setState(() => _erreur = "Impossible d'ouvrir l'appareil photo");
    }
  }

  Future<void> _envoyer() async {
    if (_choix.isEmpty) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final service = context.read<PhotoService>();
    final photos = context.read<PhotosProvider>();
    final navigator = Navigator.of(context);
    final format = DateFormat('yyyy-MM-dd');

    setState(() {
      _envoi = true;
      _erreur = '';
      _nombre = _choix.length;
      _courant = 0;
      _progression = 0;
    });

    final echecs = <_Choix>[];
    var reussis = 0;
    var derniereErreur = '';
    for (final c in List.of(_choix)) {
      if (!mounted) return;
      setState(() {
        _courant++;
        _progression = 0;
      });
      try {
        await service.envoyer(
          chemin: c.fichier.path,
          nomFichier: c.fichier.name,
          description: _description.text.trim(),
          motsCles: _motsCles.text.trim(),
          datePriseDeVue: format.format(c.date),
          onProgress: (p) {
            if (mounted) setState(() => _progression = p);
          },
        );
        reussis++;
      } on ApiException catch (e) {
        echecs.add(c);
        derniereErreur = '${c.fichier.name} : ${e.message}';
      }
    }
    if (!mounted) return;

    if (reussis > 0) photos.rafraichir();
    if (echecs.isEmpty) {
      notifier(reussis > 1 ? '$reussis photos ajoutées' : 'Photo ajoutée');
      navigator.pop();
    } else {
      setState(() {
        // On garde seulement celles qui ont échoué pour pouvoir réessayer
        _choix
          ..clear()
          ..addAll(echecs);
        _erreur = derniereErreur;
        _envoi = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_envoi,
      child: Scaffold(
        appBar: AppBar(title: const Text('Ajouter des photos')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _envoi ? null : _depuisGalerie,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galerie'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _envoi ? null : _depuisCamera,
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('Appareil photo'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'jpg, png, gif, webp - 10 Mo maximum',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                if (_choix.isNotEmpty)
                  SizedBox(
                    height: 96,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _choix.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => _Apercu(
                        fichier: _choix[i].fichier,
                        onRetirer: _envoi ? null : () => setState(() => _choix.removeAt(i)),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  enabled: !_envoi,
                  maxLength: Validators.maxTexte,
                  decoration: const InputDecoration(
                    labelText: 'Description (facultative)',
                    helperText: 'Pour toutes les photos',
                  ),
                  validator: Validators.description,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _motsCles,
                  enabled: !_envoi,
                  maxLength: Validators.maxTexte,
                  decoration: const InputDecoration(
                    labelText: 'Mots-clés (facultatifs)',
                    hintText: 'plage, été',
                  ),
                  validator: Validators.motsCles,
                ),
                if (_erreur.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  MessageErreur(_erreur),
                ],
                const SizedBox(height: 16),
                if (_envoi) ...[
                  LinearProgressIndicator(value: _progression),
                  const SizedBox(height: 8),
                  Text(
                    _nombre > 1
                        ? 'Envoi de la photo $_courant sur $_nombre - ${(_progression * 100).round()} %'
                        : 'Envoi en cours - ${(_progression * 100).round()} %',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                ],
                BoutonChargement(
                  label: _choix.length > 1 ? 'Envoyer ${_choix.length} photos' : 'Envoyer',
                  chargement: _envoi,
                  onPressed: _choix.isEmpty ? null : _envoyer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Apercu extends StatelessWidget {
  const _Apercu({required this.fichier, required this.onRetirer});

  final XFile fichier;
  final VoidCallback? onRetirer;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(fichier.path),
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            cacheWidth: 300,
            errorBuilder: (_, _, _) => const SizedBox(
              width: 96,
              height: 96,
              child: Icon(Icons.image_not_supported_outlined),
            ),
          ),
        ),
        if (onRetirer != null)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton.filledTonal(
              visualDensity: VisualDensity.compact,
              iconSize: 16,
              tooltip: 'Retirer',
              onPressed: onRetirer,
              icon: const Icon(Icons.close),
            ),
          ),
      ],
    );
  }
}
