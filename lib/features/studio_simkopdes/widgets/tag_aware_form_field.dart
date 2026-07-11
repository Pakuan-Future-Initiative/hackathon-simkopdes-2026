import 'package:flutter/material.dart';

import '../databasetag/models/data_tag_field.dart';
import 'tag_aware_form_controller.dart';

/// Satu baris field form yang sadar kode_tag: teks bebas (kode_tag tak
/// dikenal/kosong), teks auto-filled (`single`), dropdown (`list`), atau
/// readonly mengikuti dropdown pasangannya (`derived`).
class TagAwareFormField extends StatelessWidget {
  final TagAwareFormController controller;
  final String formKey;
  final Color accent;

  const TagAwareFormField({
    super.key,
    required this.controller,
    required this.formKey,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final field = controller.field(formKey);
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _badge(field),
              const SizedBox(height: 6),
              _input(field),
            ],
          ),
        );
      },
    );
  }

  Widget _badge(TagAwareFieldState field) {
    final String text;
    final IconData icon;
    if (!field.isAutoFilled) {
      text = 'Isi Manual';
      icon = Icons.edit_outlined;
    } else if (field.isDropdown) {
      text = 'Pilih dari Data';
      icon = Icons.list_alt_rounded;
    } else if (field.isDerived) {
      text = 'Otomatis Mengikuti';
      icon = Icons.sync_alt_rounded;
    } else {
      text = 'Terisi dari Data Koperasi';
      icon = Icons.check_circle;
    }
    final color = field.isAutoFilled ? const Color(0xFF2E7D32) : Colors.grey.shade600;
    final bg = field.isAutoFilled ? const Color(0xFFE8F5E9) : Colors.grey.shade200;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _input(TagAwareFieldState field) {
    if (field.isDropdown) {
      final tagDef = field.tagDef!;
      final rows = controller.dropdownRows(field);
      return DropdownButtonFormField<String>(
        initialValue: field.dropdownValue,
        decoration: _decoration(field.label),
        items: [
          for (final row in rows)
            DropdownMenuItem(
              value: row[tagDef.valueField]?.toString(),
              child: Text(row[tagDef.labelField]?.toString() ?? ''),
            ),
        ],
        onChanged: (value) {
          if (value != null) controller.onDropdownChanged(formKey, value);
        },
      );
    }

    final isNumber = field.tagDef?.tipeInput == DataTagInputType.number;
    return TextField(
      controller: field.controller,
      readOnly: field.isDerived,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: field.isDerived ? TextStyle(color: Colors.grey.shade700) : null,
      decoration: _decoration(field.label).copyWith(
        fillColor: field.isDerived ? Colors.grey.shade100 : Colors.white,
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      );
}
