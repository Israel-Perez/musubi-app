import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/core/config/app_config.dart';
import 'package:musubi_app/core/network/amazon_trust.dart';
import 'package:musubi_app/core/network/api_client.dart';

/// SCRUM-131 (MASVS-NETWORK-2): el cliente de la API solo confia en las raices
/// de Amazon con HTTPS; en desarrollo (HTTP local) no cambia nada. La prueba
/// contra el servidor real esta en `test/integration/tls_pinning_test.dart`.
void main() {
  test('las cinco raices se cargan en un contexto TLS', () {
    expect(AmazonTrust.context, returnsNormally);
    expect(
      '-----BEGIN CERTIFICATE-----'.allMatches(AmazonTrust.pem),
      hasLength(5),
    );
  });

  test('con HTTPS (staging y produccion) Dio usa el cliente con pinning', () {
    final dio = createApiClient(
      AppConfig.parse(
        environment: 'prod',
        apiBaseUrl: 'https://api.musubiapp.com.mx',
      ),
    );

    final adapter = dio.httpClientAdapter;
    expect(adapter, isA<IOHttpClientAdapter>());
    expect((adapter as IOHttpClientAdapter).createHttpClient, isNotNull);
  });

  test('con HTTP local (desarrollo) no hay pinning', () {
    final dio = createApiClient(
      AppConfig.parse(environment: 'dev', apiBaseUrl: 'http://10.0.2.2:5080'),
    );

    final adapter = dio.httpClientAdapter;
    expect(
      adapter is IOHttpClientAdapter && adapter.createHttpClient != null,
      isFalse,
    );
    expect(AmazonTrust.appliesTo(Uri.parse('http://10.0.2.2:5080')), isFalse);
    expect(
      AmazonTrust.appliesTo(Uri.parse('https://api.musubiapp.com.mx')),
      isTrue,
    );
  });
}
