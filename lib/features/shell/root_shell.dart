import 'package:flutter/material.dart';

import '../home/pages/beranda_page.dart';
import '../profile/pages/profil_page.dart';
import '../studio_simkopdes/pages/studio_home_page.dart';

/// Shell utama aplikasi: menampung bottom navigation (Beranda, Studio,
/// Profil) dan mengarahkan ke fitur Studio SIMKOPDES yang sudah ada
/// (lihat [StudioHomePage]) tanpa membangunnya ulang.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  static const Color kPrimary = Color(0xFF095666);

  int _selectedIndex = 0;

  void _goToStudioTab() {
    setState(() => _selectedIndex = 1);
  }

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      BerandaPage(onOpenStudio: _goToStudioTab),
      // Fitur Studio SIMKOPDES yang sudah ada, dipakai langsung sebagai tab.
      const StudioHomePage(),
      const ProfilPage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: kPrimary,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome_outlined),
            activeIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Studio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
