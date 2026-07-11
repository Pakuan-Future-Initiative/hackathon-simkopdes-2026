import 'package:flutter/material.dart';

import 'features/shell/root_shell.dart';
import 'features/studio_simkopdes/data/design_repository.dart';
import 'features/studio_simkopdes/data/shape_asset_data.dart';
import 'features/studio_simkopdes/data/sqlite_design_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Desain hasil builder dipersistensi lokal via SQLite (lihat tabel `designs`).
  DesignRepositoryHolder.registerDefaultFactory(
    () => const SqliteDesignRepository(),
  );

  // Scan folder assets/shapes/ supaya shape custom langsung tampil di menu
  // Shape (lihat assets/shapes/README.md untuk cara menambah shape baru).
  await ShapeAssetData.loadCustomShapes();

  runApp(const SimkopdesStudioApp());
}

class SimkopdesStudioApp extends StatelessWidget {
  const SimkopdesStudioApp({super.key});

  static const Color kPrimary = Color(0xFF095666); // Teal SIMKOPDES

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIMKOPDES Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kPrimary,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      home: const RootShell(),
    );
  }
}
