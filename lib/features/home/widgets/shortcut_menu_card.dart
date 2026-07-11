import 'package:flutter/material.dart';

class ShortcutMenuItem {
  const ShortcutMenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.richLabel,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  /// Opsional: potongan teks dengan gaya berbeda-beda (mis. sebagian lebih
  /// besar/bold), dirender lewat `Text.rich` menggantikan [label] biasa.
  final List<TextSpan>? richLabel;
}

/// Card putih rounded berisi menu shortcut di bagian atas halaman Beranda,
/// diikuti tombol "Lihat Semua".
class ShortcutMenuCard extends StatelessWidget {
  const ShortcutMenuCard({
    super.key,
    required this.items,
    required this.onLihatSemua,
  });

  final List<ShortcutMenuItem> items;
  final VoidCallback onLihatSemua;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final item in items)
                Expanded(child: _ShortcutTile(item: item)),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          InkWell(
            onTap: onLihatSemua,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chevron_right_rounded,
                      size: 18, color: Colors.grey.shade700),
                  const SizedBox(width: 4),
                  Text(
                    'Lihat Semua',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.item});

  final ShortcutMenuItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: item.color, size: 26),
            ),
            const SizedBox(height: 8),
            item.richLabel != null
                ? Text.rich(
                    TextSpan(children: item.richLabel),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  )
                : Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
          ],
        ),
      ),
    );
  }
}
