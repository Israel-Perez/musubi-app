import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:musubi_app/app/musubi_app.dart';
import 'package:musubi_app/core/platform/device_integrity.dart';
import 'package:musubi_app/core/widgets/musubi_icons.dart';
import 'package:musubi_app/core/widgets/musubi_snack.dart';
import 'package:musubi_app/features/chat/presentation/chat_providers.dart';
import 'package:musubi_app/features/notifications/presentation/notification_providers.dart';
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
      ..watch(orderLiveSyncProvider)
      // SCRUM-131: aviso de un telefono con root.
      ..watch(rootWarningProvider);
    return const MusubiApp();
  }
}

/// El aviso de un telefono con root (SCRUM-131).
const rootWarning =
    'Tu teléfono tiene permisos de superusuario (root): otras apps podrían '
    'leer los datos de Musubi. Te recomendamos no guardar tu cuenta para '
    'recibir pagos en este teléfono.';

/// Al abrir la app, si el telefono tiene root (OWASP MASVS-RESILIENCE-1), lo
/// avisa una vez. No bloquea: la persona decide, y los datos sensibles viven
/// en la API, no en el telefono.
final rootWarningProvider = Provider<void>((ref) {
  unawaited(() async {
    if (!await ref.read(deviceIntegrityProvider).isRooted()) return;
    // Despues de la animacion de entrada, para que se lea.
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!ref.mounted) return;
    final messenger = ref.read(scaffoldMessengerKeyProvider).currentState;
    if (messenger == null) return;
    showMusubiSnack(
      messenger,
      rootWarning,
      icon: MusubiIcons.shield,
      tone: SnackTone.warn,
      duration: const Duration(seconds: 8),
    );
  }());
});
