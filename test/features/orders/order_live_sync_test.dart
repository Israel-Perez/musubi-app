import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/core/session/session_controller.dart';
import 'package:musubi_app/features/chat/presentation/chat_providers.dart';
import 'package:musubi_app/features/orders/domain/order_models.dart';
import 'package:musubi_app/features/orders/presentation/order_live_sync.dart';
import 'package:musubi_app/features/orders/presentation/order_providers.dart';

import '../../helpers/fake_chat.dart';
import '../../helpers/fake_orders.dart';
import '../../helpers/in_memory_token_store.dart';

/// SCRUM-130: la compra y la venta se actualizan solas. Cuando la API avisa
/// por el hub que un pedido cambio, la pantalla vuelve a pedirlo sin que nadie
/// salga y vuelva a entrar.
void main() {
  late FakeChatRealtime realtime;
  late FakeOrderRepository orders;
  late ProviderContainer container;

  setUp(() {
    realtime = FakeChatRealtime();
    orders = FakeOrderRepository(orders: [sampleOrder()]);
    container = ProviderContainer.test(
      overrides: [
        chatRealtimeProvider.overrideWithValue(realtime),
        orderRepositoryProvider.overrideWithValue(orders),
        tokenStoreProvider.overrideWithValue(InMemoryTokenStore(testTokens())),
        initialSessionTokensProvider.overrideWithValue(testTokens()),
      ],
    )..listen(orderLiveSyncProvider, (_, _) {});
  });

  Future<OrderStatus> status() async =>
      (await container.read(orderProvider('o1').future)).status;

  test('un cambio del pedido por el hub lo vuelve a pedir', () async {
    container.listen(orderProvider('o1'), (_, _) {});
    expect(await status(), OrderStatus.pending);
    // Quien vende acepta en su telefono.
    orders.stored[0] = sampleOrder(status: OrderStatus.confirmed);
    expect(
      await status(),
      OrderStatus.pending,
      reason: 'sin aviso, sigue igual',
    );

    realtime.changed('order', 'o1', conversationId: 'c1');
    await Future<void>.delayed(Duration.zero);

    expect(await status(), OrderStatus.confirmed);
  });

  test('el aviso de otro pedido o de otro tipo no lo toca', () async {
    container.listen(orderProvider('o1'), (_, _) {});
    expect(await status(), OrderStatus.pending);
    orders.stored[0] = sampleOrder(status: OrderStatus.confirmed);

    realtime
      ..changed('order', 'otro')
      ..changed('reservation', 'o1');
    await Future<void>.delayed(Duration.zero);

    expect(await status(), OrderStatus.pending);
  });

  test(
    'con sesion, el tiempo real se enciende solo (no al abrir Mensajes)',
    () {
      container.read(chatConnectionProvider);

      expect(realtime.starts, 1);
    },
  );
}
