@Tags(['integration', 'security'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/core/network/amazon_trust.dart';

import 'support/live_api.dart';

/// SCRUM-131 (OWASP MASVS-NETWORK-2, Mobile Top 10 M5): el pinning contra los
/// servidores reales. La API de produccion (certificado de ACM) pasa; un sitio
/// con un certificado valido de otra autoridad se rechaza, como lo haria un
/// proxy que intercepta el trafico. Corre con las pruebas de integracion (con
/// red).
void main() {
  group('Certificate pinning (raices de Amazon)', skip: liveSkip, () {
    Future<int> get(String url) async {
      final client = AmazonTrust.client();
      addTearDown(client.close);
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    }

    test('la API de produccion pasa', () async {
      expect(await get('https://api.musubiapp.com.mx/health/ready'), 200);
    });

    test('un certificado de otra autoridad se rechaza', () async {
      await expectLater(
        get('https://www.google.com/'),
        throwsA(isA<HandshakeException>()),
      );
    });
  });
}
