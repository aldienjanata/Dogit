import 'dart:io';

/// Override HTTP client untuk memperbaiki DNS resolution di Android
/// yang kadang gagal saat kondisi jaringan tertentu (WiFi + Airplane Mode, dll).
class DogitHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.connectionTimeout = const Duration(seconds: 15);
    client.idleTimeout = const Duration(seconds: 15);
    return client;
  }
}

void configureHttpOverrides() {
  HttpOverrides.global = DogitHttpOverrides();
}
