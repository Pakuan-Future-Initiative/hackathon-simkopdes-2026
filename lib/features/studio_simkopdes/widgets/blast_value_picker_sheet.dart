import 'package:flutter/material.dart';

import '../databasetag/services/database_tag_repository.dart';
import 'blast_field_picker_sheet.dart';

/// Bottom sheet langkah 2 Blasting: checklist semua baris data dari
/// `source_ref` field terpilih (mis. semua produk), lalu tombol "Export All"
/// mengembalikan baris-baris yang dicentang ke pemanggil.
class BlastValuePickerSheet extends StatefulWidget {
  final BlastFieldOption option;
  final Color accentColor;

  const BlastValuePickerSheet({
    super.key,
    required this.option,
    required this.accentColor,
  });

  static Future<List<Map<String, dynamic>>?> show(
    BuildContext context, {
    required BlastFieldOption option,
    required Color accentColor,
  }) {
    return showModalBottomSheet<List<Map<String, dynamic>>>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          BlastValuePickerSheet(option: option, accentColor: accentColor),
    );
  }

  @override
  State<BlastValuePickerSheet> createState() => _BlastValuePickerSheetState();
}

class _BlastValuePickerSheetState extends State<BlastValuePickerSheet> {
  late final List<Map<String, dynamic>> _rows;
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _rows = DatabaseTagRepository.instance.listRows(
      widget.option.tagDef.sourceRef!,
    );
  }

  String _valueOf(Map<String, dynamic> row) =>
      row[widget.option.tagDef.valueField]?.toString() ?? '';

  String _labelOf(Map<String, dynamic> row) =>
      row[widget.option.tagDef.labelField]?.toString() ?? '';

  bool get _allSelected => _rows.isNotEmpty && _selected.length == _rows.length;

  void _toggleAll(bool? value) {
    setState(() {
      if (value == true) {
        _selected
          ..clear()
          ..addAll(_rows.map(_valueOf));
      } else {
        _selected.clear();
      }
    });
  }

  void _toggleRow(Map<String, dynamic> row, bool? value) {
    setState(() {
      final id = _valueOf(row);
      if (value == true) {
        _selected.add(id);
      } else {
        _selected.remove(id);
      }
    });
  }

  void _confirm() {
    final chosen =
        _rows.where((row) => _selected.contains(_valueOf(row))).toList();
    Navigator.of(context).pop(chosen);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.75,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih ${widget.option.tagDef.label}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Satu file akan dibuat untuk tiap pilihan yang dicentang.',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            CheckboxListTile(
              value: _allSelected,
              onChanged: _toggleAll,
              activeColor: widget.accentColor,
              title: const Text(
                'Pilih Semua',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                children: [
                  for (final row in _rows)
                    CheckboxListTile(
                      value: _selected.contains(_valueOf(row)),
                      onChanged: (v) => _toggleRow(row, v),
                      activeColor: widget.accentColor,
                      title: Text(_labelOf(row)),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _selected.isEmpty ? null : _confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.accentColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Export All (${_selected.length})',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
