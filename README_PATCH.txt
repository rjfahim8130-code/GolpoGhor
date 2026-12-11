Web offline-screen fix
======================

Cause:
  NetworkCheck used dart:io InternetAddress.lookup — fails on Flutter Web
  → isOnline=false → Splash navigates to /offline every time.

Fix:
1. lib/core/utils/network_check.dart
   - web: HTTP probe, default online if probe fails
   - mobile: DNS + HTTP fallback
2. network_check_io.dart / network_check_stub.dart
   - conditional dart:io for native only
3. splash_screen.dart
   - never force RouteNames.offline when kIsWeb

After push + web deploy, open:
  https://rjfahim8130-code.github.io/GolpoGhor/
