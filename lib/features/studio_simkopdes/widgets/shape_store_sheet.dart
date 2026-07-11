import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/shape_asset_data.dart';
import '../models/shape_asset.dart';

/// Bottom sheet daftar shape yang bisa ditambahkan ke kanvas.
/// Mengembalikan [ShapeAsset] terpilih, atau null jika ditutup.
class ShapeStoreSheet {
  const ShapeStoreSheet._();

  static Future<ShapeAsset?> show(BuildContext context, {required Color accent}) {
    return showModalBottomSheet<ShapeAsset>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pilih Shape',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: ShapeAssetData.all.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (context, index) {
                      final shape = ShapeAssetData.all[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () =>
                            Navigator.of(sheetContext).pop(shape),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              shape.isCustomSvg
                                  ? SvgPicture.asset(
                                      shape.svgAssetPath!,
                                      width: 28,
                                      height: 28,
                                      placeholderBuilder: (_) => Icon(
                                        shape.icon,
                                        size: 28,
                                        color: accent,
                                      ),
                                    )
                                  : Icon(shape.icon, size: 28, color: accent),
                              const SizedBox(height: 8),
                              Text(
                                shape.name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
