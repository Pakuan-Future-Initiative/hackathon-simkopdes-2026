import 'package:flutter/material.dart';

import '../data/mock_bank_data.dart';
import '../models/design_template.dart';
import '../utils/template_accent.dart';
import 'template_form_page.dart';

/// Detail template: preview, info singkat, dan tombol "Gunakan Template".
class TemplateDetailPage extends StatelessWidget {
  final DesignTemplate template;

  const TemplateDetailPage({super.key, required this.template});

  Color get _accent => getMockTemplateAccent(template);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Template',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Preview mockup sederhana, proporsi mengikuti format asli
          // template agar tidak gepeng/terpotong.
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: _accent.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: AspectRatio(
              aspectRatio: template.canvasFormat.aspectRatio,
              child: FittedBox(
                fit: BoxFit.contain,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Icon(
                    template.category.icon,
                    size: 72,
                    color: _accent,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            template.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _chip(template.category.label, _accent),
              _chip(template.outputSize, Colors.grey.shade700),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            template.description,
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () async {
                // Auto-fill dari Bank Data (Database Tag) lalu buka form.
                final profile = await const MockBankData().fetchProfile();
                if (!context.mounted) return;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TemplateFormPage(
                      template: template,
                      initialProfile: profile,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit_document),
              label: const Text('Gunakan Template'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
