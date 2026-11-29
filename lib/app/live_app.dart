import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:musubi_app/app/musubi_app.dart';
import 'package:musubi_app/features/chat/presentation/chat_providers.dart';
import 'package:musubi_app/features/orders/presentation/order_live_sync.dart';

/// La app con el tiempo real encendido desde que se inicia sesion
/// (SCRUM-130), no solo al abrir `Mensajes`: los mensajes, el acuerdo con IA y
/// los cambios de los pedidos y apartados llegan sin que nadie recargue. La
/// usan `main()` y la suite del telefono, que tienen la configuracion real; las
/// pruebas de pantallas montan [MusubiApp] directamente.
class LiveApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(chatConnectionProvider)
      ..watch(orderLiveSyncProvider);
    return const MusubiApp();
  }
}
