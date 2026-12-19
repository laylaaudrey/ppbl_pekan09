# Perubahan dibandingkan ZIP revisi teman

+ ditambahkan; ~ disesuaikan; - file lokal/generasi otomatis tidak dipaketkan.

```text
+ .gitignore
+ lib/models/community_report_model.dart
~ lib/models/news_model.dart
~ lib/models/notification_model.dart
~ lib/models/user_model.dart
~ lib/screens/dashboard_page.dart
~ lib/screens/features/create_news_page.dart
+ lib/screens/features/my_reports_page.dart
~ lib/screens/features/news_detail_page.dart
~ lib/screens/features/news_list_page.dart
~ lib/screens/features/notifications_page.dart
~ lib/screens/main_navigation.dart
~ lib/services/cache_service.dart
+ lib/widgets/notification_bell.dart
+ macos/.gitignore
+ macos/Flutter/Flutter-Debug.xcconfig
+ macos/Flutter/Flutter-Release.xcconfig
+ macos/Flutter/GeneratedPluginRegistrant.swift
+ macos/Podfile
+ macos/Runner/AppDelegate.swift
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_32.png
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_512.png
+ macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png
+ macos/Runner/Base.lproj/MainMenu.xib
+ macos/Runner/Configs/AppInfo.xcconfig
+ macos/Runner/Configs/Debug.xcconfig
+ macos/Runner/Configs/Release.xcconfig
+ macos/Runner/Configs/Warnings.xcconfig
+ macos/Runner/DebugProfile.entitlements
+ macos/Runner/Info.plist
+ macos/Runner/MainFlutterWindow.swift
+ macos/Runner/Release.entitlements
+ macos/Runner.xcodeproj/project.pbxproj
+ macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist
+ macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme
+ macos/Runner.xcworkspace/contents.xcworkspacedata
+ macos/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist
+ macos/RunnerTests/RunnerTests.swift
- .flutter-plugins-dependencies (file lokal/generasi otomatis)
- ios/Flutter/Generated.xcconfig (file lokal/generasi otomatis)
- ios/Flutter/flutter_export_environment.sh (file lokal/generasi otomatis)
- linux/flutter/ephemeral/.plugin_symlinks/connectivity_plus (file lokal/generasi otomatis)
- linux/flutter/ephemeral/.plugin_symlinks/file_selector_linux (file lokal/generasi otomatis)
- linux/flutter/ephemeral/.plugin_symlinks/image_picker_linux (file lokal/generasi otomatis)
- linux/flutter/ephemeral/.plugin_symlinks/path_provider_linux (file lokal/generasi otomatis)
- linux/flutter/ephemeral/.plugin_symlinks/shared_preferences_linux (file lokal/generasi otomatis)
- linux/flutter/ephemeral/.plugin_symlinks/url_launcher_linux (file lokal/generasi otomatis)
- mitigasi.iml (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/connectivity_plus (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/file_selector_windows (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/flutter_inappwebview_windows (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/geolocator_windows (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/image_picker_windows (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/path_provider_windows (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/permission_handler_windows (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/shared_preferences_windows (file lokal/generasi otomatis)
- windows/flutter/ephemeral/.plugin_symlinks/url_launcher_windows (file lokal/generasi otomatis)
```

Pemeriksaan statis pada paket final:
- PHP lint: 74 file PHP di app, routes, database, config, bootstrap, tests; tanpa kesalahan sintaks.
- 83 referensi route ke method controller ditemukan; semua method tersedia.
- 135 pemanggilan route bernama literal di Blade: semua nama tersedia.
- 112 import/export relatif Dart: semua file target tersedia.
- Aset yang dideklarasikan aktif dalam pubspec tersedia.
- Endpoint inti profil, berita, edukasi, laporan, revisi, dan notifikasi ditemukan.
Batasan: tidak ada Composer/Flutter SDK/PDO MySQL di lingkungan pemeriksaan; aplikasi belum dijalankan, migration dan pengujian end-to-end belum dilakukan. Pemeriksaan statis bukan jaminan bebas bug. UI belum dirender pada perangkat.
