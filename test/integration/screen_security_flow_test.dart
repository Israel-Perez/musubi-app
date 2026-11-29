@Tags(['integration', 'security'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/core/errors/api_failure.dart';
import 'package:musubi_app/features/chat/presentation/chat_providers.dart';
import 'package:musubi_app/features/genai/presentation/agreement_providers.dart';
import 'package:musubi_app/features/listings/domain/listing_models.dart';
import 'package:musubi_app/features/listings/presentation/listings_providers.dart';
import 'package:musubi_app/features/marketplace/domain/home_feed.dart';
import 'package:musubi_app/features/purchase_requests/domain/wanted_models.dart';
import 'package:musubi_app/features/purchase_requests/presentation/wanted_providers.dart';
import 'package:musubi_app/features/reputation/domain/reputation_models.dart';
import 'package:musubi_app/features/reputation/presentation/reputation_providers.dart';

import 'support/live_api.dart';
import 'support/live_flows.dart';

/// Ajeno es como inexistente (OWASP API1, BOLA): la API responde 404 o 403,
/// nunca el recurso.
final Matcher _denied = throwsA(
  isA<ApiFailure>().having((f) => f.status, 'status', anyOf(403, 404)),
);

final Matcher _inappropriate = throwsA(
  isA<ApiFailure>()
      .having((f) => f.status, 'status', 422)
      .having((f) => f.code, 'code', startsWith('moderation.')),
);

const _coat = NewWanted(
  title: 'Bata de laboratorio talla M',
  category: 'laboratorio',
  budgetCents: 30000,
  quantity: 1,
);

/// SCRUM-128 (auditoria v2): pruebas de seguridad por pantalla, con las
/// pantallas reales de la app (sus repositorios y su sesion) contra la API
/// real. Cada grupo es una pantalla de la maqueta: otra persona no puede ver
/// ni cambiar lo que no es suyo (BOLA, OWASP API1) y lo inapropiado no se
/// guarda (lineamiento 16). La autenticacion de cada endpoint la cubre
/// `endpoint_security_test.dart`.
void main() {
  group('Seguridad por pantalla contra la API real', skip: liveSkip, () {
    late LiveSession valeria;
    late LiveSession ana;
    late LiveSession outsider;
    late ProductSummary product;

    setUpAll(() async {
      valeria = await liveUser(name: 'Valeria Integración');
      ana = await liveUser();
      outsider = await liveUser(name: 'Otra Persona');
      product = await publishProduct(valeria, title: 'Calculadora Casio');
    });
    tearDownAll(() {
      valeria.dispose();
      ana.dispose();
      outsider.dispose();
    });

    test('Mis productos: nadie edita, pausa, vende ni borra una publicación '
        'ajena', () async {
      final listings = outsider.read(listingsRepositoryProvider);

      await expectLater(
        listings.update(
          product.id,
          const ListingUpdate(
            title: 'Ya es mía',
            description: 'Cambiada por otra persona.',
            category: 'calculadoras',
            priceCents: 100,
            condition: ProductCondition.used,
            usedDetail: UsedDetail.good,
          ),
        ),
        _denied,
      );
      await expectLater(listings.pause(product.id), _denied);
      await expectLater(listings.setStock(product.id, 0), _denied);
      await expectLater(listings.markSold(product.id), _denied);
      await expectLater(listings.delete(product.id), _denied);

      // Sigue igual para quien la publico.
      final mine = await valeria.read(listingsRepositoryProvider).mine();
      expect(
        mine.singleWhere((p) => p.product.id == product.id).product.title,
        'Calculadora Casio',
      );
    });

    test('Chat: nadie lee ni escribe en una conversación ajena', () async {
      final conversation = await openChat(ana, product.id);
      final chat = outsider.read(chatRepositoryProvider);

      await expectLater(chat.conversation(conversation.id), _denied);
      await expectLater(chat.messages(conversation.id), _denied);
      await expectLater(
        chat.send(conversation.id, 'Hola, soy otra persona'),
        _denied,
      );
      await expectLater(chat.markRead(conversation.id), _denied);
    });

    test(
      'Acuerdo con IA: nadie lo pide sobre una conversación ajena',
      () async {
        final conversation = await openChat(ana, product.id);

        await expectLater(
          outsider.read(agreementRepositoryProvider).request(conversation.id),
          _denied,
        );
        expect(
          await outsider
              .read(agreementRepositoryProvider)
              .byConversation(conversation.id)
              .catchError((Object _) => null),
          isNull,
        );
      },
    );

    test('Mis solicitudes: nadie edita, cierra ni ve las ofertas de una '
        'solicitud ajena', () async {
      final request = await ana.read(wantedRepositoryProvider).publish(_coat);
      final wanted = outsider.read(wantedRepositoryProvider);

      await expectLater(wanted.update(request.id, _coat), _denied);
      await expectLater(wanted.close(request.id), _denied);
      await expectLater(wanted.cancel(request.id), _denied);
      await expectLater(wanted.receivedOffers(request.id), _denied);
    });

    test('Calificar: nadie califica un pedido que no es suyo', () async {
      final order = await placeOrder(ana, (await openChat(ana, product.id)).id);

      await expectLater(
        outsider
            .read(reputationRepositoryProvider)
            .rate(order.id, const NewRating(stars: 1, comment: 'No lo compré')),
        _denied,
      );
    });

    test('Se busca: una solicitud inapropiada no se publica', () async {
      await expectLater(
        ana
            .read(wantedRepositoryProvider)
            .publish(
              const NewWanted(
                title: 'Busco algo [[inapropiado]]',
                category: 'laboratorio',
                budgetCents: 30000,
                quantity: 1,
              ),
            ),
        _inappropriate,
      );
    });

    test('Vender: una publicación inapropiada no se publica', () async {
      await expectLater(
        publishProduct(valeria, title: 'Calculadora [[inapropiado]]'),
        _inappropriate,
      );
    });
  });
}
