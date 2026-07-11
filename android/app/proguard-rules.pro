# Flutter engine & plugin glue code harus dipertahankan utuh (dipanggil lewat
# platform channel/reflection) supaya tidak ke-strip R8 saat shrinkResources +
# minifyEnabled aktif.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
