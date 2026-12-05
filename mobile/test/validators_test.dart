import 'package:flutter_test/flutter_test.dart';
import 'package:photobomb/utils/image_utils.dart';
import 'package:photobomb/utils/validators.dart';

void main() {
  group('Validators', () {
    test('champs obligatoires', () {
      expect(Validators.nom('  '), 'Le nom est obligatoire');
      expect(Validators.nom('Ines'), isNull);
      expect(Validators.alias(''), "L'alias est obligatoire");
      expect(Validators.alias('ines'), isNull);
    });

    test('email : obligatoire puis format', () {
      expect(Validators.email(''), "L'email est obligatoire");
      expect(Validators.email('abc'), "L'email n'est pas valide");
      expect(Validators.email('abc@mail'), "L'email n'est pas valide");
      expect(Validators.email(' test@mail.com '), isNull);
    });

    test('mot de passe : 8 caractères minimum', () {
      const message = 'Le mot de passe doit contenir au moins 8 caractères';
      expect(Validators.motDePasse('1234567'), message);
      expect(Validators.motDePasse(''), message);
      expect(Validators.motDePasse('12345678'), isNull);
    });

    test('confirmation identique au mot de passe', () {
      expect(Validators.confirmation('abcdefgh', 'abcdefgH'),
          'Les mots de passe ne sont pas identiques');
      expect(Validators.confirmation('abcdefgh', 'abcdefgh'), isNull);
    });

    test('description et mots-clés : 255 caractères maximum', () {
      expect(Validators.description('a' * 255), isNull);
      expect(Validators.description('a' * 256),
          'La description ne doit pas dépasser 255 caractères');
      expect(Validators.motsCles('a' * 256),
          'Les mots-clés ne doivent pas dépasser 255 caractères');
    });
  });

  group('Images', () {
    test('type MIME déduit de l\'extension (insensible à la casse)', () {
      expect(mimeFromFilename('a.JPG'), 'image/jpeg');
      expect(mimeFromFilename('a.jpeg'), 'image/jpeg');
      expect(mimeFromFilename('a.png'), 'image/png');
      expect(mimeFromFilename('a.gif'), 'image/gif');
      expect(mimeFromFilename('a.webp'), 'image/webp');
      expect(mimeFromFilename('a.pdf'), isNull);
      expect(mimeFromFilename('sans_extension'), isNull);
      expect(mediaTypeFromFilename('x.png')?.mimeType, 'image/png');
    });

    test('format et taille refusés avec les messages du web', () {
      expect(validateImage('a.txt', 10), 'a.txt : format non pris en charge (jpg, png, gif, webp)');
      expect(validateImage('a.png', maxImageBytes + 1), 'a.png : image trop lourde (10 Mo maximum)');
      expect(validateImage('a.png', maxImageBytes), isNull);
    });
  });
}
