@Tags(['integration', 'security'])
library;

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/core/errors/api_failure.dart';
import 'package:musubi_app/core/network/api_client.dart';

import 'support/live_api.dart';

/// El catalogo canonico de la API (musubi-api `docs/endpoints.md`). Lo pasa
/// `scripts/run_integration_tests.ps1`.
const _catalogPath = String.fromEnvironment('MUSUBI_API_CATALOG');

/// Las pantallas de la maqueta que usa cada recurso de la API.
const _screens = <String, String>{
  'ping': 'Arranque',
  'auth': 'Registro, inicio de sesión y contraseña',
  'account': 'Ajustes → Privacidad (dos pasos y eliminar mi cuenta)',
  'profiles': 'Perfil, Perfil-vendedor y Ajustes',
  'careers': 'Ajustes → Datos personales',
  'categories': 'Vender y Filtrar',
  'products': 'Inicio, Buscar, Producto, Vender y Mis productos',
  'favorites': 'Favoritos',
  'saved-searches': 'Buscar → Avísame y Mis alertas',
  'conversations': 'Chat y Mensajes',
  'reports': 'Reportar',
  'blocks': 'Bloquear',
  'wanted': 'Se busca, Mis solicitudes y Yo tengo',
  'orders': 'Pedido, pagos, entrega y Calificar',
  'reservations': 'Apartados',
  'payouts': 'Cuenta para recibir pagos',
  'notifications': 'Notificaciones',
  'agreements': 'Chat → Acuerdo con IA',
  'recommendations': 'Inicio → Recomendado para ti',
  'admin': 'Administración',
};

/// Una fila del catalogo que consume la app.
class _Row {
  const new(this.method, this.path, this.auth, this.screen);

  final String method;
  final String path;
  final String auth;

  /// La pantalla que dice el catalogo (columna "Consumidor").
  final String screen;

  String get resource => path.split('/')[3];
  bool get admin => auth.contains('Roles = "admin"');
  bool get anonymous => auth.contains('AllowAnonymous');

  /// La ruta con ids de relleno: la autorizacion se decide antes de buscar
  /// el recurso, asi que no hace falta que exista.
  String get concrete => path.replaceAllMapped(
    RegExp(r'\{([^}]+)\}'),
    (m) => switch (m.group(1)) {
      'name' => 'foto.webp',
      'slug' => 'libros',
      _ => '0123456789abcdef01234567',
    },
  );

  @override
  String toString() => '$method $path';
}

List<_Row> _readCatalog() {
  final row = RegExp(
    r'^\|\s*(GET|POST|PUT|PATCH|DELETE)\s*\|\s*(/[^\s|]*)\s*\|([^|]*)\|',
  );
  final screen = RegExp(r'`musubi-app`\s*(.*)$');
  return [
    for (final line in File(_catalogPath).readAsLinesSync())
      if (row.firstMatch(line) case final m? when line.contains('musubi-app'))
        _Row(
          m.group(1)!,
          m.group(2)!,
          m.group(3)!,
          screen
                  .firstMatch(line.trimRight().replaceFirst(RegExp(r'\|$'), ''))
                  ?.group(1)
                  ?.trim() ??
              '',
        ),
  ];
}

/// Pide la ruta con el cliente de la app (sus interceptores y su sesion) y
/// devuelve el error como lo ve la pantalla, o `null` si respondio bien.
Future<ApiFailure?> _call(LiveSession session, _Row row) async {
  try {
    await session
        .read(dioProvider)
        .request<Object?>(
          row.concrete,
          data: row.method == 'GET' || row.method == 'DELETE'
              ? null
              : <String, Object?>{},
          options: Options(method: row.method),
        );
    return null;
  } on DioException catch (error) {
    return ApiFailure.fromDio(error);
  }
}

/// SCRUM-128 (auditoria v2: "¿en que pantallas con consumo de endpoints no se
/// implementaron pruebas de seguridad?"). Recorre **cada** fila del catalogo
/// que consume la app, agrupada por la pantalla que la usa, con el cliente
/// real de la app contra la API real (OWASP API2 y API5, MASVS-AUTH):
/// - lo que pide sesion, sin sesion responde 401 `auth.unauthorized`;
/// - lo de administracion, con una cuenta normal responde 403;
/// - lo publico no pide sesion.
/// Una ruta nueva del catalogo queda cubierta sin escribir nada.
void main() {
  final skip =
      liveSkip ?? (_catalogPath.isEmpty ? 'Falta MUSUBI_API_CATALOG' : null);
  final rows = skip == null ? _readCatalog() : <_Row>[];

  group('Seguridad por endpoint, agrupada por pantalla', skip: skip, () {
    late LiveSession visitor;
    late LiveSession ana;

    setUpAll(() async {
      visitor = LiveSession.visitor();
      ana = await liveUser();
    });
    tearDownAll(() {
      visitor.dispose();
      ana.dispose();
    });

    test('el catálogo trae las filas que consume la app', () {
      expect(rows.length, greaterThanOrEqualTo(120));
      expect(rows.where((r) => r.admin), isNotEmpty);
      expect(rows.where((r) => r.anonymous), isNotEmpty);
      final unknown = rows
          .map((r) => r.resource)
          .toSet()
          .difference(_screens.keys.toSet());
      expect(unknown, isEmpty, reason: 'recurso sin pantalla en _screens');
    });

    for (final screen in _screens.entries) {
      final mine = rows.where((r) => r.resource == screen.key).toList();
      if (mine.isEmpty) continue;
      group(screen.value, () {
        for (final row in mine) {
          final name = '$row · ${row.screen}';
          if (row.anonymous) {
            test('$name: pública, no pide sesión', () async {
              final failure = await _call(visitor, row);
              expect(failure?.status, isNot(anyOf(401, 403)), reason: name);
            });
            continue;
          }
          test('$name: sin sesión, 401', () async {
            final failure = await _call(visitor, row);
            expect(failure?.status, 401, reason: name);
            expect(failure?.code, ApiFailure.unauthorized, reason: name);
          });
          if (row.admin) {
            test('$name: con una cuenta normal, 403', () async {
              final failure = await _call(ana, row);
              expect(failure?.status, 403, reason: name);
            });
          }
        }
      });
    }
  });
}
