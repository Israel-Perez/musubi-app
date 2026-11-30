import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// SCRUM-131 (OWASP MASVS-RESILIENCE-1, Mobile Top 10 M7): si el telefono tiene
/// root. En Android revisa las senales comunes (binario `su`, Magisk, build con
/// `test-keys`) en `MainActivity.kt`, canal `musubi/integrity`. Sin paquete ni
/// permisos, y no manda nada a ningun lado.
abstract interface class DeviceIntegrity {
  /// `true` si hay senales de root; `false` si no, o si no se puede saber.
  Future<bool> isRooted();
}

class PlatformDeviceIntegrity implements DeviceIntegrity {
  const new();

  static const _channel = MethodChannel('musubi/integrity');

  @override
  Future<bool> isRooted() async {
    try {
      return await _channel.invokeMethod<bool>('isRooted') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

/// En pruebas, un fake.
final deviceIntegrityProvider = Provider<DeviceIntegrity>(
  (ref) => const PlatformDeviceIntegrity(),
);
