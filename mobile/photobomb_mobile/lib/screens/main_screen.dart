import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/fond_aurore.dart';
import 'albums_screen.dart';
import 'dashboard_screen.dart';
import 'photos_screen.dart';
import 'search_screen.dart';

// Ecran principal apres la connexion : 4 onglets en bas
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _onglet = 0;

  void _logout() {
    Session.vider();
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    const titres = ['Tableau de bord', 'Toutes les photos', 'Mes albums', 'Recherche'];
    return Scaffold(
      appBar: AppBar(
        // icone du logo + titre de l'onglet
        title: Row(
          children: [
            Image.asset('assets/photobomb-icone.png', width: 32),
            const SizedBox(width: 10),
            // Flexible : le titre est coupe proprement si l'ecran est petit
            Flexible(child: Text(titres[_onglet], overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          // Sprint 3 : albums que les autres m'ont partages
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Partagés avec moi',
            onPressed: () => Navigator.pushNamed(context, '/partages'),
          ),
          // mode sombre / clair
          IconButton(
            icon: Icon(modeSombre.value ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            tooltip: modeSombre.value ? 'Mode clair' : 'Mode sombre',
            onPressed: () => modeSombre.value = !modeSombre.value,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Mon profil',
            onPressed: () => Navigator.pushNamed(context, '/profil'),
          ),
          IconButton(icon: const Icon(Icons.logout), tooltip: 'Déconnexion', onPressed: _logout),
        ],
      ),
      // on recree l'ecran a chaque changement d'onglet : les donnees sont rechargees
      // fond anime derriere les onglets
      body: FondAurore(
        child: [
          const DashboardScreen(),
          const PhotosScreen(),
          const AlbumsScreen(),
          const SearchScreen(),
        ][_onglet],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: (i) => setState(() => _onglet = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Tableau'),
          NavigationDestination(icon: Icon(Icons.photo_library_outlined), label: 'Photos'),
          NavigationDestination(icon: Icon(Icons.photo_album_outlined), label: 'Albums'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
        ],
      ),
    );
  }
}
