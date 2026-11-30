import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:musubi_app/core/config/app_config.dart';
import 'package:musubi_app/core/network/amazon_trust.dart';
import 'package:musubi_app/core/network/api_client.dart';
import 'package:musubi_app/core/network/api_paths.dart';
import 'package:musubi_app/core/network/offline_cache.dart';
import 'package:musubi_app/core/session/session_controller.dart';
import 'package:musubi_app/features/auth/presentation/auth_providers.dart';
import 'package:musubi_app/features/chat/data/http_chat_repository.dart';
import 'package:musubi_app/features/chat/data/signalr_chat_realtime.dart';
import 'package:musubi_app/features/chat/domain/chat_models.dart';
import 'package:musubi_app/features/chat/domain/chat_repository.dart';

/// Conversaciones y bandeja (HU-20, HU-22), con sesion. En pruebas, un fake.
final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => HttpChatRepository(
    ref.watch(dioProvider),
    ref.watch(appConfigProvider).apiBaseUrl,
  ),
);

/// Margen para renovar el access token antes de abrir el WebSocket.
const _tokenMargin = Duration(minutes: 1);

/// Tiempo real del chat: conectado mientras haya sesion. En pruebas, un fake.
final chatRealtimeProvider = Provider<ChatRealtime>((ref) {
  final apiBaseUrl = ref.watch(appConfigProvider).apiBaseUrl;
  final realtime = SignalRChatRealtime(
    apiBaseUrl: apiBaseUrl,
    // SCRUM-131: el WebSocket tambien solo confia en las raices de Amazon.
    connect: AmazonTrust.appliesTo(apiBaseUrl)
        ? (uri) => WebSocket.connect(
            uri.toString(),
            customClient: AmazonTrust.client(),
          )
        : null,
    readToken: () async {
      final current = ref.read(sessionControllerProvider);
      if (current is! SignedIn) return null;
      final now = ref.read(clockProvider)();
      if (current.tokens.accessExpiresAt.isBefore(now.add(_tokenMargin))) {
        // Renueva por el mismo camino que el resto de la app (AuthInterceptor
        // en cola): un refresh token usado dos veces cierra la sesion (02-03).
        await ref
            .read(dioProvider)
            .get<void>(ApiPaths.conversations, queryParameters: {'limit': 1});
      }
      return switch (ref.read(sessionControllerProvider)) {
        SignedIn(:final tokens) => tokens.accessToken,
        Visitor() => null,
      };
    },
  );
  ref.onDispose(() => unawaited(realtime.stop()));
  return realtime;
});

/// Enciende el tiempo real al iniciar sesion (lo vigila `MusubiApp`, SCRUM-130)
/// y lo apaga al cerrarla: los mensajes, el acuerdo con IA y los cambios de los
/// pedidos y apartados llegan sin recargar.
final chatConnectionProvider = Provider<void>((ref) {
  final signedIn = ref.watch(
    sessionControllerProvider.select((s) => s is SignedIn),
  );
  final realtime = ref.watch(chatRealtimeProvider);
  if (signedIn) {
    realtime.start();
  } else {
    unawaited(realtime.stop());
  }
});

/// Cada mensaje que llega en tiempo real.
final StreamProvider<ChatMessage> chatIncomingProvider =
    StreamProvider<ChatMessage>(
      (ref) => ref.watch(chatRealtimeProvider).messages,
    );

/// HU-65: "Escribiendo…" de la otra persona.
final StreamProvider<TypingSignal> chatTypingProvider =
    StreamProvider<TypingSignal>(
      (ref) => ref.watch(chatRealtimeProvider).typing,
    );

/// HU-65: alguien abrio una conversacion ("Leído").
final StreamProvider<ReadSignal> chatReadsProvider = StreamProvider<ReadSignal>(
  (ref) => ref.watch(chatRealtimeProvider).reads,
);

/// HU-65: los bytes de una foto del chat (con sesion: la API solo la da a los
/// participantes). Se queda en memoria mientras la app vive.
final FutureProviderFamily<Uint8List, String> chatPhotoProvider =
    FutureProvider.family<Uint8List, String>(
      (ref, path) => ref.watch(chatRepositoryProvider).photo(path),
      retry: (_, _) => null,
    );

/// El id de cada conversacion cuyo acuerdo con IA cambio (HU-34).
final StreamProvider<String> chatAgreementChangesProvider =
    StreamProvider<String>(
      (ref) => ref.watch(chatRealtimeProvider).agreementChanges,
    );

/// Bandeja por pestana. Se vuelve a pedir al llegar un mensaje.
final FutureProviderFamily<InboxPage, InboxFilter> inboxProvider =
    FutureProvider.autoDispose.family<InboxPage, InboxFilter>((ref, filter) {
      refreshWithOfflineCopies(ref, const {ApiPaths.conversations});
      ref.listen(chatIncomingProvider, (_, next) {
        if (next.hasValue) ref.invalidateSelf();
      });
      return ref.watch(chatRepositoryProvider).inbox(filter: filter);
    }, retry: (_, _) => null);
