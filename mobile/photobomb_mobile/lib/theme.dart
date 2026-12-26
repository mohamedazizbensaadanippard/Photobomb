import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Couleurs prises dans le logo PhotoBOMB! (bleu marine, turquoise, orange)
class Couleurs {
  static const marine = Color(0xFF14284B); // texte principal
  static const texteDoux = Color(0xFF64748B); // petits textes gris
  static const turquoise = Color(0xFF169C9C); // liens, onglet actif
  static const turquoiseClair = Color(0xFFE4F5F4);
  static const orange = Color(0xFFF39A2B); // bouton principal (Ajouter des photos)
  static const fond = Color(0xFFF8FAFB);
  static const bord = Color(0xFFE3E9EE);
  static const sombre = Color(0xFF0D1A2E); // fond de l'accueil et de la visionneuse
  static const clair = Color(0xFF9FD9D6); // texte turquoise clair sur fond sombre
  static const danger = Color(0xFFD14343);
  static const succes = Color(0xFF2F9E5B);

  // couleurs des cases quand il n'y a pas encore de photo
  static const teintes = [
    Color(0xFF1AA6A6), Color(0xFF173A6B), Color(0xFFF39A2B),
    Color(0xFF3CC8AA), Color(0xFF6B7CAE), Color(0xFFE5B45A),
  ];
}

// Mode sombre : false = clair, true = sombre (change avec le bouton de l'ecran principal)
final ValueNotifier<bool> modeSombre = ValueNotifier<bool>(false);

// Theme de toute l'application : police Poppins + couleurs du logo.
// sombre = true : fond bleu nuit et texte clair.
ThemeData themePhotobomb({bool sombre = false}) {
  final fond = sombre ? const Color(0xFF0D1A2E) : Couleurs.fond;
  final carte = sombre ? const Color(0xFF162338) : Colors.white;
  final texte = sombre ? const Color(0xFFE6EDF5) : Couleurs.marine;

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Couleurs.turquoise,
      brightness: sombre ? Brightness.dark : Brightness.light,
      primary: Couleurs.turquoise,
      secondary: Couleurs.orange,
      surface: carte,
    ),
    scaffoldBackgroundColor: fond,
    cardColor: carte,
  );

  return base.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: texte,
      displayColor: texte,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: texte,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.poppins(
          fontSize: 20, fontWeight: FontWeight.w700, color: texte),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: carte,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Couleurs.bord),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Couleurs.bord),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Couleurs.orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: carte,
      indicatorColor: sombre ? const Color(0xFF123B40) : Couleurs.turquoiseClair,
    ),
  );
}
