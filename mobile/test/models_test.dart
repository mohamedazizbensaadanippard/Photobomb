import 'package:flutter_test/flutter_test.dart';
import 'package:photobomb/models/page_photos.dart';
import 'package:photobomb/models/photo.dart';
import 'package:photobomb/models/user.dart';
import 'package:photobomb/providers/photos_provider.dart';

const _userJson = {
  'id': 1,
  'nom': 'Test',
  'alias': 'test',
  'email': 'test@mail.com',
  'photoProfil': null,
  'role': 'USER',
  'dateInscription': '2026-12-01T10:00:00',
};

const _photoJson = {
  'id': 5,
  'nomFichier': '3f2a.jpg',
  'description': 'Vacances à Bizerte',
  'motsCles': 'plage, été',
  'datePriseDeVue': '2026-08-15',
  'dateUpload': '2026-11-27T14:30:00',
  'albumId': null,
};

void main() {
  test('User.fromJson et AuthResponse.fromJson', () {
    final user = User.fromJson(_userJson);
    expect(user.id, 1);
    expect(user.email, 'test@mail.com');
    expect(user.photoProfil, isNull);
    expect(user.initiales, 'TE');

    final auth = AuthResponse.fromJson({'token': 'abc.def', 'user': _userJson});
    expect(auth.token, 'abc.def');
    expect(auth.user.alias, 'test');
    expect(User.fromJson(user.toJson()).email, user.email);
  });

  test('Photo.fromJson, mots-clés et date de regroupement', () {
    final photo = Photo.fromJson(_photoJson);
    expect(photo.nomFichier, '3f2a.jpg');
    expect(photo.description, 'Vacances à Bizerte');
    expect(photo.listeMotsCles, ['plage', 'été']);
    expect(photo.dateGroupe, '2026-08-15');
    expect(photo.albumId, isNull);

    // Sans date de prise de vue : date d'upload
    final sansPrise = Photo.fromJson({..._photoJson, 'datePriseDeVue': null});
    expect(sansPrise.dateGroupe, '2026-11-27');
  });

  test('PagePhotos.fromJson', () {
    final page = PagePhotos.fromJson({
      'content': [_photoJson],
      'page': 1,
      'size': 24,
      'totalElements': 57,
      'totalPages': 3,
    });
    expect(page.content, hasLength(1));
    expect(page.content.first.id, 5);
    expect(page.page, 1);
    expect(page.totalElements, 57);
    expect(page.totalPages, 3);
  });

  test('grouperParDate : plus récent en premier', () {
    final photos = [
      Photo.fromJson({..._photoJson, 'id': 1, 'datePriseDeVue': '2026-01-01'}),
      Photo.fromJson({..._photoJson, 'id': 2, 'datePriseDeVue': '2026-03-01'}),
      Photo.fromJson({..._photoJson, 'id': 3, 'datePriseDeVue': '2026-01-01'}),
    ];
    final groupes = grouperParDate(photos);
    expect(groupes.map((g) => g.key), ['2026-03-01', '2026-01-01']);
    expect(groupes.last.value.map((p) => p.id), [1, 3]);
  });
}
