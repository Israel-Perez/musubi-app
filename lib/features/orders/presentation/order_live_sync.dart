import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:musubi_app/features/chat/presentation/chat_providers.dart';
import 'package:musubi_app/features/orders/presentation/order_providers.dart';

/// SCRUM-130: la compra y la venta se actualizan solas. Cada vez que la API
/// avisa por el hub que un pedido o un apartado cambio (`changed`: aceptado,
/// pago validado, entregado, cancelado, "Ya llegué"…), se vuelven a pedir las
/// pantallas que lo muestran, sin que nadie salga y vuelva a entrar. La
/// conexion la enciende [chatConnectionProvider] al iniciar sesion.
final orderLiveSyncProvider = Provider<void>((ref) {
  final subscription = ref.watch(chatRealtimeProvider).changes.listen((change) {
    switch (change.type) {
      case 'order':
        ref
          ..invalidate(orderProvider(change.id))
          ..invalidate(transferProvider(change.id))
          ..invalidate(recentOrdersProvider)
          ..invalidate(salesProvider)
          ..invalidate(myOrdersProvider);
        if (change.conversationId case final conversationId?) {
          // El aviso "Pedido #MS-NNNN" del chat.
          ref.invalidate(openOrderProvider(conversationId));
        }
      case 'reservation':
        ref
          ..invalidate(reservationProvider(change.id))
          ..invalidate(myReservationsProvider);
    }
  });
  ref.onDispose(subscription.cancel);
});
