import 'package:flutter/material.dart';

/// Card putih dengan dua tab ("Simpanan Mu" / "Riwayat Pengaduan") dan
/// empty state sederhana. Belum terhubung ke data asli.
class SimpananTabCard extends StatefulWidget {
  const SimpananTabCard({super.key});

  @override
  State<SimpananTabCard> createState() => _SimpananTabCardState();
}

class _SimpananTabCardState extends State<SimpananTabCard> {
  int _selectedTab = 0;

  static const _tabs = ['Simpanan Mu', 'Riwayat Pengaduan'];
  static const _tabIcons = [Icons.savings_rounded, Icons.report_gmailerrorred_rounded];
  static const _emptyTitles = ['Belum ada data simpanan', 'Belum ada riwayat pengaduan'];
  static const _emptySubtitles = [
    'Verifikasi akunmu terlebih dahulu untuk melihat data simpanan',
    'Pengaduan yang kamu ajukan akan muncul di sini',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              for (int i = 0; i < _tabs.length; i++)
                Expanded(child: _TabButton(
                  label: _tabs[i],
                  icon: _tabIcons[i],
                  selected: _selectedTab == i,
                  onTap: () => setState(() => _selectedTab = i),
                )),
            ],
          ),
          const SizedBox(height: 24),
          Icon(Icons.inbox_rounded, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            _emptyTitles[_selectedTab],
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            _emptySubtitles[_selectedTab],
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  static const Color kPrimary = Color(0xFF095666);

  @override
  Widget build(BuildContext context) {
    final color = selected ? kPrimary : Colors.grey.shade500;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kPrimary.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
