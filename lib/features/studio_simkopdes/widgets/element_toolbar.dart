import 'package:flutter/material.dart';

/// Toolbar mengambang kecil untuk elemen terpilih di builder.
///
/// Isi: Depan, Hapus. Resize lewat handle sentuh di kanvas (bukan tombol).
/// Metadata TIDAK diatur di sini — pemetaan metadata teks/gambar terjadi di
/// form setelah tombol Simpan (`AssignDesignMetadataPage`), bukan saat
/// menata elemen di kanvas.
class ElementFloatingToolbar extends StatelessWidget {
  final Color accent;
  final VoidCallback onBringForward;
  final VoidCallback onDelete;

  const ElementFloatingToolbar({
    super.key,
    required this.accent,
    required this.onBringForward,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Expanded(
            child: _btn(Icons.flip_to_front, 'Depan', accent, onBringForward),
          ),
          Expanded(
            child: _btn(
              Icons.delete_outline,
              'Hapus',
              Colors.red.shade600,
              onDelete,
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
