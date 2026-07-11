import 'package:flutter/material.dart';

import '../../profile/data/mock_koperasi_account_profile.dart';
import '../../profile/models/koperasi_account_profile.dart';
import '../widgets/artikel_koperasi_section.dart';
import '../widgets/shortcut_menu_card.dart';
import '../widgets/simpanan_tab_card.dart';

/// Halaman Beranda (entry point utama aplikasi).
///
/// Menampilkan menu shortcut, termasuk pintu masuk ke fitur Studio SIMKOPDES
/// yang sudah ada ([onOpenStudio]), ringkasan simpanan, dan artikel koperasi.
class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key, required this.onOpenStudio});

  /// Dipanggil saat kartu "Studio SIMKOPDES" ditekan. RootShell mengarahkan
  /// ini ke tab Studio agar bottom navigation tetap tersinkron.
  final VoidCallback onOpenStudio;

  static const Color kPrimary = Color(0xFF095666);
  static const Color kBg = Color(0xFFF3F4F6);

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final KoperasiAccountProfileLoader _loader = const KoperasiAccountProfileLoader();
  late final Future<KoperasiAccountProfile> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loader.load();
  }

  void _fiturBelumTersedia(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur ini akan segera hadir')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BerandaPage.kBg,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 20,
              20,
              48,
            ),
            decoration: const BoxDecoration(
              color: BerandaPage.kPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat datang,',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                FutureBuilder<KoperasiAccountProfile>(
                  future: _profileFuture,
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.data?.manajerKoperasi ?? '...',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -32),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  ShortcutMenuCard(
                    onLihatSemua: () => _fiturBelumTersedia(context),
                    items: [
                      ShortcutMenuItem(
                        icon: Icons.groups_rounded,
                        label: 'Informasi\nAnggota',
                        color: Colors.purple,
                        onTap: () => _fiturBelumTersedia(context),
                      ),
                      ShortcutMenuItem(
                        icon: Icons.info_rounded,
                        label: 'Informasi\nKoperasi',
                        color: Colors.blue,
                        onTap: () => _fiturBelumTersedia(context),
                      ),
                      ShortcutMenuItem(
                        icon: Icons.auto_awesome_rounded,
                        label: 'Karya\nby Simkopdes',
                        richLabel: const [
                          TextSpan(
                            text: 'Karya',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),
                          TextSpan(
                            text: '\nby Simkopdes',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ],
                        color: BerandaPage.kPrimary,
                        onTap: widget.onOpenStudio,
                      ),
                      ShortcutMenuItem(
                        icon: Icons.campaign_rounded,
                        label: 'Pengaduan\nKoperasi',
                        color: Colors.orange,
                        onTap: () => _fiturBelumTersedia(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SimpananTabCard(),
                  const SizedBox(height: 20),
                  const ArtikelKoperasiSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
