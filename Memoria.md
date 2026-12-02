# Memoria del proyecto — musubi-app

## Corrección de infra 0.3.13 (01-Dic-2026)

- Fila de la matriz (sección compartida): eliminar una cuenta con conversaciones daba 500 por un permiso de S3 en la API. La app no cambia.

## README al día (01-Dic-2026, SCRUM-132)

- README actualizado con lo que hay hoy: seguridad (dos pasos, bloqueo, re-autenticación, WAF, TLS de punta a punta, pinning), observabilidad (X-Ray), respaldos, SonarCloud y los conteos de pruebas al 01-Dic-2026. Los conteos de la app contra la API salen de correr cada archivo con `run_integration_tests.ps1 -Tests <archivo> -SkipCoverage`.

## Nivel fintech (01-Dic-2026, SCRUM-132, app `1.0.0+18`)

- "Guardar cuenta" (`Cuenta-pagos`) pide la contraseña con `ConfirmPasswordSheet`; la contraseña equivocada se queda en la hoja y los demás errores vuelven al formulario. La API `0.5.0-alpha.55` la exige: la `1.0.0+17` ya no puede guardar una CLABE.
- La API exige el código del correo a los administradores: `liveAdmin()` usa la sesión de la verificación de la cuenta nueva (ya trae el rol) y, si la cuenta ya existía, hace el segundo paso con `liveCodeFor(after:)`.
- Fila de la matriz (sección compartida) para API `0.5.0-alpha.55` y app `1.0.0+18`.

## HU-02 ampliada con SCRUM-131 (30-Nov-2026)

- Sección "Ampliación SCRUM-131" (requisitos 7 a 9: bloqueo, segundo paso y el interruptor de Privacidad) en `spec.md`, `task.md` (T2) y `plan.md`, y las pruebas en `docs/trazabilidad.md`. La auditoría repetida la encontró faltante.

## Trazas buscables (30-Nov-2026, SCRUM-131)

- Fila de la matriz (sección compartida) para infra `0.3.12` con la misma API `0.5.0-alpha.54`. La app no cambia.

## Trazas de la API (30-Nov-2026, SCRUM-131)

- Fila de la matriz (sección compartida) para la API `0.5.0-alpha.54` con infra `0.3.11` (trazas con OpenTelemetry y X-Ray). La app no cambia.

## SonarCloud (30-Nov-2026, SCRUM-131)

- Job `sonarcloud` en `ci-pr.yml` con `SonarSource/sonarqube-scan-action` v8.4.1 y la cobertura del job `test` (`coverage-lcov`). Configuración en `sonar-project.properties` (organización `israel-perez`, proyecto `Israel-Perez_musubi-app`).
- **Errores a evitar:** el token va en **Secrets**, nunca en Variables. Con "Automatic Analysis" encendido en SonarCloud, el análisis del CI falla.

## TLS de punta a punta (30-Nov-2026, SCRUM-131)

- Fila de la matriz (sección compartida) para la infra `0.3.8`: CloudFront llega al balanceador por HTTPS. La app no cambia (el pinning es con el certificado de CloudFront, que sigue igual).

## Lote 1.0.0+17 a la prueba cerrada (30-Nov-2026)

- Lleva SCRUM-131: pinning, aviso de root y la verificación en dos pasos. Necesita la API `0.5.0-alpha.53` (desplegada; bloqueo, dos pasos y WAF probados en producción).
- Va a `alpha` porque producción sigue esperando a Google (SCRUM-124). "Seguridad de los datos" no cambia.

## SCRUM-131 (30-Nov-2026): seguridad de nivel fintech

- **Pinning:** `AmazonTrust` (las 4 raíces de Amazon y Starfield Services G2). `SecurityContext()` empieza sin las raíces del sistema. En desarrollo (HTTP local) no aplica. Probado contra producción: la API pasa y `www.google.com` (otra autoridad) da `HandshakeException`.
- **Root:** canal `musubi/integrity` sin paquete ni permisos; el aviso sale 2 s después de abrir, una vez, con `showMusubiSnack` de 8 s.
- **Dos pasos:** el `202` de `/auth/login` es `TwoStepRequired` (no `ApiFailure`), así las llamadas existentes a `signIn` no cambian. "Reenviar código" vuelve a iniciar sesión con la contraseña (solo en memoria mientras la pantalla está abierta). `Privacidad` usa un `SingleChildScrollView`: con la sección "Seguridad", la lista perezosa dejaba "Eliminar mi cuenta" sin construir y las pruebas no lo encontraban.
- **Errores a evitar:** `currentConfiguration.uri` no cambia con `context.push`: para revisar una pantalla empujada busca su texto.
- Necesita la API `0.5.0-alpha.53` (sección compartida de `docs/versionado.md`). Sale a Google Play en el siguiente lote, con permiso.

## Google Play para la evaluación (29-Nov-2026)

- El docente es tester de la prueba cerrada y descarga la `1.0.0+16` desde Play el 02-Dic-2026. La usuaria la probó en el teléfono.
- El plazo para producción es el 04-Dic-2026 (SCRUM-124): se promueve la versión vigente desde Play Console cuando Google habilite la pista.

## Lote 1.0.0+16 a la prueba cerrada (30-Nov-2026)

- Lleva SCRUM-130: la compra y la venta en tiempo real (`LiveApp`), la hoja sobre el teclado y el motivo al no poder eliminar la cuenta. Necesita la API `0.5.0-alpha.52`.
- Va a `alpha` porque producción sigue esperando a Google (SCRUM-124). "Seguridad de los datos" no cambia.

## SCRUM-130 (30-Nov-2026): compra y venta en tiempo real, avisos con contexto y teclado

- **Antes:** la compra y la venta no se actualizaban solas: el hub solo mandaba mensajes, acuerdos, "escribiendo…" y "leído", y además solo se conectaba al abrir `Mensajes`. Por eso, al aceptar o validar el pago, la otra persona tenía que salir y volver a entrar.
- **Ahora:** la API `0.5.0-alpha.52` manda `changed` `{ type, id, conversationId }` en cada cambio de pedido o apartado. `LiveApp` enciende el tiempo real al iniciar sesión y `orderLiveSyncProvider` invalida los proveedores del pedido y de los apartados.
- **Decisión:** `LiveApp` vive en `main()` y no en `MusubiApp`, porque el tiempo real necesita `appConfigProvider` y 178 pruebas de pantallas montan `MusubiApp` sin él.
- **Avisos:** el contexto ("Ana · Calculadora Casio") lo pone la API; la app no cambia.
- **Eliminar cuenta:** con compras, ventas o apartados en curso, la API responde 409 `account.pending_processes` y la hoja muestra el motivo sin cerrar la sesión.
- **Teclado:** `MusubiSheet` suma `viewInsets.bottom`, así "Confirma tu contraseña" sube con el teclado.

## SCRUM-129 (29-Nov-2026): pruebas de seguridad por pantalla y por endpoint

- **`endpoint_security_test.dart` (139):** lee `musubi-api/docs/endpoints.md` (`--dart-define=MUSUBI_API_CATALOG`, lo pasa `run_integration_tests.ps1`) y, por cada fila que consume la app, agrupada por pantalla (`_screens`, por recurso), llama con el `dioProvider` real.
  - Sin sesión: 401 `auth.unauthorized`.
  - Administración con una cuenta normal: 403.
  - Lo público no pide sesión.
  - Los ids son de relleno: la autorización se decide antes de buscar el recurso.
- **`screen_security_flow_test.dart` (7):** BOLA en Mis productos, Chat, Acuerdo con IA, Mis solicitudes y Calificar (403 o 404, nunca el recurso), y moderación en Vender y Se busca.
- La integración pasa de 60 a 206 pruebas. El guard de cobertura sigue en 128 filas y 1 excepción.
- **Errores a evitar:** en el catálogo, la columna "Consumidor" dice la pantalla (no el repositorio); el grupo sale del recurso (`/api/v1/<recurso>`). Un recurso nuevo sin entrada en `_screens` hace fallar la prueba a propósito.

## SCRUM-128 (29-Nov-2026): escaneo de seguridad en el CD

- `release-play` corre Trivy `fs` sobre `pubspec.lock` antes de compilar: SBOM en CycloneDX (artefacto `sbom-musubi-app-<versión>`, 90 días) y compuerta con CRITICAL que tenga arreglo. Es la misma imagen de Trivy, fijada por digest, que usa musubi-api.
- README al día: 129 endpoints consumidos y la moderación del texto con el filtro de palabras y Gemini.
- El `release-play` de `1.0.0+15` falló porque Gradle no pudo descargar el plugin de Kotlin de Maven (error de red, igual que el `build-apk` del CI). Si vuelve a pasar: `gh run rerun`.
- Fila `0.5.0-alpha.51` en `docs/versionado.md` (sección compartida).

## Lote 1.0.0+15 a la prueba cerrada (27-Nov-2026)

- Lleva la ofuscación (SCRUM-125), la corrección de push (SCRUM-126) y el aviso y los términos enlazados a la landing (SCRUM-127). Va a `alpha` porque Google pidió 14 días más de prueba cerrada antes de producción (SCRUM-124).
- Primer AAB con `--obfuscate`: sin el secreto `FIREBASE_CRASHLYTICS_SA_JSON`, las trazas de Crashlytics de esta versión salen ofuscadas.
- "Seguridad de los datos" no cambia.

## SCRUM-127 (27-Nov-2026): aviso y términos enlazados a la landing

- `LandingLink` ("Consúltalo también en musubiapp.com.mx/…") al final del aviso de privacidad y de los términos (lineamiento 16). Abre el navegador con `webPageProvider` (canal nativo `musubi/web`, `Intent.ACTION_VIEW`, sin paquete ni permisos). Solo abre `https://musubiapp.com.mx`: lo revisan `LandingPages.allowed` en Dart y `openLandingPage` en Kotlin.
- La ruta real de la landing es `/privacidad` (`/aviso-de-privacidad` da 404) y `/terminos`.
- El aviso dice ahora cómo se modera: fotos con Rekognition, texto público con el léxico y Gemini (API `0.5.0-alpha.50`) y el chat solo con el léxico. "Seguridad de los datos" no cambia: el contenido público ya está declarado como compartido con Google (HU-60).
- **Errores a evitar:** una prueba que abre la misma pantalla legal dos veces se cuelga, porque `rootBundle` guarda la carga del asset ligada a la primera prueba. Sobrescribe `legalDocumentProvider` con un texto fijo.
- Fila `0.5.0-alpha.50` en `docs/versionado.md` (sección compartida).

## SCRUM-126 (26-Nov-2026): "FCM Registration failed!" ya no es una falla fatal

- Crashlytics vio en `1.0.0 (14)` una falla **fatal** en `FirebasePushService.register`: `[firebase_messaging/unknown] java.io.IOException: FCM Registration failed!`. Pasó en un `sdk_gphone64_arm64` con Android 16, seguramente el reporte previo al lanzamiento de Play. `PushCoordinator` llamaba al registro con `unawaited` y sin `try`, así que el error subía como no controlado.
- **Arreglo:** `PushCoordinator.register` y la baja al cerrar sesión atrapan el error y lo mandan a Crashlytics como **no fatal** ("Registro en FCM" / "Baja en FCM"). La app sigue sin push y reintenta en el siguiente arranque o inicio de sesión (RNF-15). Sin reintentos en bucle.
- **Errores a evitar:** todo `unawaited(...)` que llame a un plugin nativo necesita su `try`. Un error no atrapado llega a `PlatformDispatcher.onError` y Crashlytics lo cuenta como bloqueo, aunque la app no se cierre.
- Entra a Play con la siguiente subida (los lotes juntan varias correcciones).

## SCRUM-125 (26-Nov-2026): código Dart ofuscado en release

- `release-play` compila con `--obfuscate --split-debug-info=build/symbols` (OWASP Mobile M7, MASVS-RESILIENCE). R8 ya encogía las clases de Android.
- **Decisión:** los símbolos nunca se guardan como artefacto ni en un release, porque el repo es público y con ellos se deshace la ofuscación. Van directo a Crashlytics con `firebase-tools@15.35.0` si existe el secreto opcional `FIREBASE_CRASHLYTICS_SA_JSON` (entorno `google-play`); si no, se descartan y las trazas de esa versión salen ofuscadas. Cómo crearlo: `docs/play/README.md`.
- **Errores a evitar:** con la ofuscación, `runtimeType.toString()` da nombres como `a3`; no lo uses para decidir nada. Hoy solo `CrashScrubber` lo usa, para agrupar.
- Fila `0.5.0-alpha.49` en `docs/versionado.md` (sección compartida, rate limit global de la API, SCRUM-125).

## Lote 1.0.0+14 a Google Play (26-Nov-2026, SCRUM-87)

- Con la API `0.5.0-alpha.48` (`infra-up` del 26-Nov-2026, ya en producción): HU-62, HU-58, HU-63, HU-65, HU-61, HU-59, HU-60, HU-42 y Crashlytics (SCRUM-108). Notas en `docs/play/whatsnew/whatsnew-es-419`.
- **Antes de enviarla:** "Seguridad de los datos" (fotos y contenido compartidos con Google; registros de fallas y diagnóstico). Detalle en `docs/play/README.md`.
- **Producción:** si Play todavía no abre la pista (12 testers durante 14 días), se sube a `alpha` y se pide el acceso.

## Trabajo en curso — SCRUM-108: Crashlytics

- **Qué:** `lib/core/observability/crash_reporter.dart`.
  - Los fallos no controlados (`FlutterError.onError`, `PlatformDispatcher.onError`) y los 5xx o fallas desconocidas de la API (`CrashReportingInterceptor` en los dos clientes) van a Crashlytics.
  - Todo pasa por `CrashScrubber`.
  - Solo en release con `google-services.json`: el manifiesto lo deja apagado y `FirebaseCrashReporter` lo enciende.
  - "Enviar un error de prueba" en Administración comprueba el tablero.
- **Excepción del stack:** `firebase_crashlytics` 6.1.0 y el plugin de Gradle 3.0.8 (`plan.md` de 02-01).
- **Para revisar (26-Nov-2026):** el aviso de privacidad suma "Fallos de la app" (sin cambiar de versión). En Play, "Registros de fallas" y "Diagnóstico" van en el siguiente lote.
- **Errores a evitar:** en un heredoc de Python, `\\n` dentro de una cadena de Dart se vuelve un salto de línea real; para buscar en el manifiesto usa una expresión regular.

## SCRUM-109 (26-Nov-2026): trazabilidad y lineamientos al día

- La trazabilidad de los dos repos refleja lo que ya está en Google Play: HU-07, 08, 11, 20, 22, 49 y 50 pasan a "Borrador con evidencia" con la versión de Play en que salieron. HU-48 en la API dice que no tiene rutas propias (usa el catálogo público). Están las specs técnicas que faltaban: 02-08 a 02-10 en la API y 02-05, 02-06 y 02-10 en la app.
- Checklist de lineamientos (`musubi-api/docs/bitacora/lineamientos-materia.md`): todo ✅ con su evidencia menos **L-01** (falta pasar Google Play a producción) y **L-19** (falta armar el `.rar` de la entrega).
- **Para revisar:** L-15c queda ✅ con la excepción documentada de Gemini, y 02-04 usa topes por ruta en lugar de un rate limit global.

## Trabajo en curso — HU-42 (SCRUM-65): indicadores de uso

- **Qué:** "Indicadores de uso" en `Ajustes` → "Administración" (solo el rol `admin`), con "Última semana" y "Último mes". Lee `GET /admin/indicators` (API `0.5.0-alpha.48`) y muestra las 9 áreas del apartado 19 de la propuesta. Cada indicador lleva su valor con unidad y su detalle; sin datos, "—".
- **Decisión técnica:** el formato lo decide la app con `unit` (`count`, `percent`, `average`, `hours`, `stars`); la API manda números, no texto.
- **Errores a evitar:** una fila de chips en una pantalla de 390 px se desborda: va en un `SingleChildScrollView` horizontal, como las pestañas de "Administración".

## Trabajo en curso — HU-60 (SCRUM-100): coincidencias por significado

- **Qué:** la lógica vive en musubi-api (embeddings de Gemini, API `0.5.0-alpha.47`). En la app no cambian pantallas ni llamadas: "Ya coinciden con lo que buscas" y los avisos de coincidencias ahora encuentran también lo que significa lo mismo.
- **Aquí:** el aviso de privacidad (los textos públicos de publicaciones y solicitudes van a Gemini sin contacto) y `docs/play/README.md` ("Otro contenido generado por el usuario" pasa a compartido en el siguiente lote).
- **Para revisar (25-Nov-2026):** que esos textos salgan solos, sin que nadie lo pida (son públicos en el campus y no son conversaciones; RNF-06 no cambia).

## Trabajo en curso — HU-59 (SCRUM-99): "Llenar con IA" desde la foto

- **Qué:** `Vender-1` suma la tarjeta "Llenar con IA" (con al menos una foto). La primera vez explica que la portada va a Gemini; luego `fillFromCover` pide `POST /products/photo-draft` (API `0.5.0-alpha.46`), llena el borrador y abre `Vender-2` para revisar. Sin IA avisa y se sigue a mano.
- **Decisiones para revisar (25-Nov-2026):**
  - El aviso de privacidad suma "Llenar con IA" (y las ideas de HU-37, que faltaban) sin cambiar su versión (`2026-10`): no pide aceptarlo otra vez porque el aviso de la app sale antes de enviar la foto.
  - En Play, "Fotos" pasa a **Compartido** en el siguiente lote (`docs/play/README.md`).
- **Decisiones técnicas:** un aviso aparte del de "Resumir acuerdo" (`SecureAiNoticeStore.photoKey`), porque envía otra cosa. Una categoría que la IA no reconoció deja la que ya había.
- **Errores a evitar:** la landing toma el aviso de `main` al construirse: después de fusionar hay que volver a desplegarla para que `/aviso-de-privacidad` lo muestre.

## Trabajo en curso — HU-61 (SCRUM-101): compartir un producto con un enlace

- **Qué:**
  - El botón de compartir de `Producto` (estaba en la maqueta y decía "llega muy pronto") abre la hoja del sistema con "{nombre} · {precio} en Musubi" y `https://musubiapp.com.mx/p/{id}`.
  - Con la app instalada, el enlace abre el producto (App Links).
  - Sin la app, la landing muestra la vista previa con Open Graph y el botón de Google Play.
- **Decisiones técnicas:**
  - El canal nativo `musubi/share` (`Intent.ACTION_SEND`) en lugar de `share_plus`: sin paquete nuevo, como el calendario de HU-62.
  - La vista previa es un Worker de Cloudflare en `musubi-landing` que solo atiende `/p/*`. WhatsApp necesita las etiquetas Open Graph en el HTML y el sitio estático no puede ponerlas por producto. El navegador sigue sin JavaScript.
  - Solo `https://musubiapp.com.mx/p/` en el `intent-filter`: un esquema propio lo podría registrar otra app.
  - Abierto desde un enlace no hay pantalla anterior: "Regresar" va a Inicio (antes `context.pop()` habría fallado).
- **Para revisar:** la vista previa es pública (los datos que la API ya da sin sesión, sin quien vende).
- **Huella de Google Play (25-Nov-2026):** `musubi-landing/src/static/.well-known/assetlinks.json` lleva la huella de la llave de subida y la de la firma de Google Play (musubi-landing#5). Si cambia la llave de firma o la de subida, hay que actualizarla ahí o App Links deja de verificarse.
- **Errores a evitar:** Edge sin interfaz en Windows no baja de unos 500 px de ancho. Una captura "de 390 px" sale recortada aunque la página esté bien: revisa a 600 px o compárala con otra página del sitio.
- **App:** sin subir la versión; va en el siguiente lote de Google Play.

## Trabajo en curso — HU-65 (SCRUM-105): fotos, "escribiendo…" y "leído" en el chat

- **Qué:** el "+" del chat envía una foto de la cámara o la galería (moderada por la API); "Valeria está escribiendo…" en tiempo real; "Leído" bajo mi último mensaje; respuestas rápidas en la primera conversación de quien compra.
- **Decisiones técnicas:**
  - La foto se baja por Dio con sesión (`chatPhotoProvider`), porque la API solo la entrega a los participantes.
  - `Typing` es una invocación del hub sin respuesta, a lo más cada 3 s; la línea se va a los 5 s o al llegar el mensaje.
  - Las respuestas rápidas solo llenan la caja: la persona revisa antes de enviar ("¿Aceptas $X?" es 10 % menos, de 10 en 10).
- **Para revisar:** la foto no se abre a pantalla completa ni se guarda en "Por enviar" sin red.
- **Errores a evitar:**
  - `dart format` junta las líneas dentro de una interpolación: los frames de prueba van en variables.
  - Después de una señal del stream, el widget test necesita dos `pump`.
- **App:** sin subir la versión; va en el siguiente lote de Google Play.

## Trabajo en curso — HU-63 (SCRUM-103): abrir al instante y consultar sin conexión

- **Qué:**
  - SQLite (`sqflite`, L-16h) guarda la primera página de `Inicio`, `Mensajes`, "Mis pedidos" y "Mis productos".
  - Las 4 pantallas abren con lo guardado y se actualizan al llegar lo nuevo (stale-while-revalidate).
  - Sin red se ve lo guardado con "Sin conexión · lo que ves puede no estar al día".
  - Un mensaje escrito sin red queda "Por enviar" y sale solo al volver la red.
  - Cerrar sesión o eliminar la cuenta borra la base.
- **Decisiones técnicas:**
  - Se guarda la respuesta JSON en un interceptor de Dio (el primero), así los parsers de los repositorios no cambian.
  - `/orders/mine` trae el código de entrega y la referencia de la transferencia: se quitan antes de escribir (`OfflineCache.sanitize`).
  - La llave de cada copia es el id de la cuenta más la ruta y la consulta, sin el host.
- **Excepción 00-01:** `sqflite` 2.4.6 y `path` 1.9.1, más `sqflite_common_ffi` 2.4.7 en las pruebas. La aprueba la usuaria al fusionar.
- **Errores a evitar:**
  - El `databaseFactory` global de sqflite lanza `StateError` en la VM: se usa `databaseFactorySqflitePlugin`.
  - En pruebas de Dart sin binding, el plugin lanza un `Error`, no una excepción. Por eso `test/flutter_test_config.dart` pone a toda la suite sobre SQLite real en memoria (`SqliteLocalStore.testFactory`).
  - `cat > /dev/null` en un comando espera la entrada para siempre.
- **App:** sin subir la versión; va en el siguiente lote de Google Play.

## Trabajo en curso — HU-58 (SCRUM-98): precio sugerido con ML

- **Qué:** "Precio sugerido: $X – $Y" en `Vender-3` (y editar) y la estimación del modelo en "Compara antes de comprar". El modelo (regresión de ML.NET por campus) vive en la API.
- **Decisiones técnicas:**
  - Es la misma tarjeta de la maqueta: con sugerencia cambia la frase de arriba y se agrega "Estimado con N precios de tu campus. Tú decides el precio."; sin ella queda el rango de la categoría.
  - `PriceQuery` es un record para que dos consultas iguales compartan el provider. El precio no va en la consulta, así que escribirlo no vuelve a pedir la sugerencia.
- **Errores a evitar:** la prueba de `Producto` que revisaba `comparison.calls == ['compare:p1']` ahora también ve `estimate:p1`.
- **App:** sin subir la versión; va en el siguiente lote de Google Play.

## Trabajo en curso — HU-62 (SCRUM-102): recordatorio de la entrega y "Ya llegué"

- **Qué:** en un pedido confirmado, la tarjeta "Entrega" de `Pedido-pago` dice cuándo y dónde, con "Agregar al calendario" y, desde 2 h antes, "Ya llegué". En el chat sale la franja con "Ya llegué" en esa misma ventana. El recordatorio de una hora antes lo manda la API (`delivery_reminder`) y `order_arrived` avisa que la otra parte llegó.
- **Decisiones técnicas:**
  - El calendario va con un intent (`ACTION_INSERT`) por el canal `musubi/calendar`: sin permiso ni paquete nuevo.
  - La ventana de "Ya llegué" (`Order.arrivalLead`, 2 h) es la misma que valida la API.
- **Para revisar:** "Agregar al calendario" sale en cualquier pedido confirmado (también días antes).
- **Integración:** la entrega del flujo es mañana, así que contra la API real se prueba el rechazo `orders.arrival_too_early`; el aviso feliz lo cubren la prueba de integración de la API (reloj adelantado) y la prueba en el celular.
- **App:** sin subir la versión; va en el siguiente lote de Google Play.
- **Error encontrado (de SCRUM-120):** en Windows, `scripts/run_integration_tests.ps1` ponía `TZ=America/Mexico_City`. El runtime de C de Windows no entiende ese formato y Dart usaba UTC como hora local, así que "Apartar" proponía horas fuera del campus y la suite de la VM fallaba según la hora del día. En Windows ahora va `TZ=CST6` (POSIX, UTC-6 todo el año); en Linux sigue la zona IANA.

## SCRUM-123: gitleaks en el CI (19-Nov-2026)

- El job `gitleaks` (8.30.1, binario oficial verificado por checksum) revisa el historial completo de Git en cada PR; en local, 0 hallazgos en 143 commits. Complementa al critic, que solo revisa el diff. El DAST con OWASP ZAP vive en musubi-api (`dast.yml`).

## SCRUM-122: documentación al día para la auditoría v2 (19-Nov-2026)

- El README es la portada del proyecto: qué hace, arquitectura, seguridad, pruebas con conteos, CI/CD y cómo correrlo. Se quitaron los "🚧 Pendiente" que ya estaban resueltos (observabilidad, dominio, Play) y lo que prometía controles que no existen (ZAP y SonarCloud).
- **Regla:** la auditoría se responde leyendo los repos. Al cerrar algo que un documento marcaba como pendiente, actualiza el README y `AGENTS.md` en el mismo PR. Si cambian mucho los conteos de pruebas, actualiza también la tabla del README.

## Trabajo en curso — SCRUM-120 (02-10): pruebas contra la API real y seguridad de la sesión

- **Qué:** la revisión contra "Prompts para evaluar v1" (16-Nov-2026) mostró que la app no tenía pruebas de integración (solo el arranque) y casi ninguna de seguridad. Ahora hay:
  - `test/integration/`: 45 pruebas, un archivo por grupo de pantallas, con los proveedores reales contra musubi-api en Development;
  - `tool/check_integration_coverage.dart`: 121 filas del catálogo llamadas y 1 excepción;
  - el job `integration` del CI;
  - `test/security/session_security_test.dart` (9).
- **Cambio en `lib/`:** el logout manda también el access token (`HttpSessionApi.revoke(..., accessToken:)`), para que la API lo revoque de inmediato (`musubi-api:02-10`). Antes un token copiado seguía sirviendo hasta 15 minutos.
- **Decisiones técnicas:**
  - Las pruebas corren en la VM de `flutter test` (sin emulador), con `ProviderContainer` y los proveedores de la app. Así entran al CI y prueban Dio, `AuthInterceptor`, la sesión y el hub de SignalR de verdad.
  - Las cuentas son reales: el código sale del log de la API (`Email:Provider=Log`).
  - Sin `MUSUBI_API_URL` se saltan: `flutter test` no depende de la API.
  - El CI usa la rama de musubi-api del mismo nombre si existe, para probar cambios coordinados antes de fusionar.
  - Excepción: `POST /notifications/devices/remove`. Al cerrar sesión la app da de baja el teléfono en FCM y ya no tiene sesión para llamar a la API.
- **Verificación (17-Nov-2026):** `flutter analyze` sin observaciones; `test/security` 14; integración 45 en verde contra la API de la rama `feature/SCRUM-120-cierre-evaluacion`; guard OK; `check_shared_sections` OK (fila `0.5.0-alpha.41`).
- **Errores a evitar:**
  - En Windows, varios procesos que agregan líneas al mismo archivo se pisan: la cobertura va en un archivo por proceso.
  - El log de la API en Windows no viene en UTF-8: se lee con `allowMalformed`.
  - `dotnet run` deja vivo el proceso hijo al detenerlo: el script corre el DLL directo.
  - Aceptar un pedido exige que quien compra haya elegido el pago (`orders.payment_missing`).
  - La hora de un apartado se elige con `PickupSlots` y el reloj del campus (UTC-6), no con el de la máquina: el CI corre en UTC y "mañana a la 1" puede pasar de las 24 h (`reservations.invalid_pickup_time`).
- **Suite en el teléfono (Auditoría v2, sección 3):**
  - `integration_test/app_test.dart` tiene 8 pruebas con las pantallas reales (`DeviceApp`).
  - `scripts/run_device_tests.ps1` levanta la API, el servidor de códigos (`tool/device_code_server.dart`) y `adb reverse`.
  - Los mismos flujos corren en la VM en `test/integration/device_flows_test.dart` (`LiveTestWidgetsFlutterBinding` fullyLive y `HttpOverrides.global = null`), así que el CI los cuida.
  - El `app_smoke_test.dart` viejo buscaba un texto que ya no existía y nunca corrió: se quitó.
  - Pendiente: correrla en un teléfono físico; en esta PC no hay ninguno conectado.
  - Errores a evitar:
    - `home-enter` es "Entrar" del visitante (lleva a iniciar sesión);
    - una lista larga solo dibuja lo visible: `DeviceApp.reveal` desplaza la pantalla;
    - `pumpAndSettle` no espera a la red real: `waitFor` hace polling.
    - La hoja de "Apartar" usa la hora del dispositivo; en el CI (UTC) propone horas fuera del campus. `run_integration_tests.ps1` corre con `TZ=America/Mexico_City`.
- **Para las HU que vengan:** una llamada nueva a la API sin su flujo en `test/integration/` rompe el job `integration`; un archivo nuevo de `lib/` que toque tokens rompe `session_security_test.dart` (skill `testing-strategy`, pasos 9 y 10).

## Lote 0.11.0+13 a Google Play (16-Nov-2026, SCRUM-87)

- Con la API `0.5.0-alpha.40` (`infra-up` del 16-Nov-2026): HU-52, HU-51, HU-55, HU-35, HU-49, HU-66, HU-18/29, HU-12, HU-36/37/38, HU-64, HU-67 y Administración (HU-39/40/41). Notas en `docs/play/whatsnew/whatsnew-es-419`.
- **Antes de enviarla a revisión:** "Seguridad de los datos" en Play Console suma la información de pago (CLABE, HU-55), el historial de búsqueda (HU-12) y el fin Personalización (HU-35). Detalle en `docs/play/README.md`.

## T61 — Insignias de confianza (16-Nov-2026, SCRUM-104, HU-64)

- "Responde en ~N" y "Vendedor confiable" (calculadas en la API `0.5.0-alpha.40`) en la tarjeta de quien vende de `Producto` y en los chips de `Perfil-vendedor` (como la maqueta); "Vendedor confiable" se arma con sus piezas (`TrustedBadge`).
- Decisiones de la usuaria (16-Nov-2026): 4.5 ★ con 5 ventas; la mediana con al menos 3 respuestas en 30 días; no en las tarjetas.
- Evidencia: format 0 · analyze 0 · `flutter test` 791 · critic PASS · capturas lado a lado de `Perfil-vendedor`. Pendiente: T5 en el celular.
- Errores a evitar: el perfil de muestra (`publicSample`) sigue sin insignias para no mover las pruebas viejas (en Ahem los chips ocupan más); usa `publicWithBadges`.

## HU-44 (SCRUM-56): coordinar la entrega, conciliada (16-Nov-2026)

- Se cumple con HU-23 (edificio de la lista con el de la carrera primero, día y hora), HU-24 (Tu pedido / Tu venta) y HU-52 (apartar); la spec cita sus pruebas. Sin código nuevo. La lista la administrará HU-41.

## HU-49 — Inicio popular y lista de recientes (12-Nov-2026, SCRUM-69)

- Se detallaron `spec.md`, `plan.md` y `task.md` para app en paralelo con `musubi-api:HU-49`; Sprint 4 según comentario Jira.
- La spec cubre la lista de recientes con cursor existente y corrige el destino previsto de “Ver todo” (hoy navega a Búsqueda).
- Decisión del usuario: cada apertura válida cuenta, incluidas anónimas y repetidas, excepto la del vendedor; Hoy es el día UTC actual y Semana los últimos 7 días UTC.
- Recientes: repositorio HTTP con cursor, fake, provider paginado con deduplicación, ruta `/recien-publicados` y navegación desde “Ver todo”. Ranking: Inicio solicita `popular?period=today|week` y convierte `views` a `ProductSummary.views`.
- Implementación de populares y recientes está presente en la rama aislada basada en `origin/main`; ranking conectado al contrato de `musubi-api:HU-49` y lista con cursor/deduplicación.
- Verificación actual (13-Nov-2026): no se pudieron ejecutar format/analyze ni `flutter test` en este worktree; el Dart disponible es 3.12.2 y `pubspec.yaml` requiere ^3.13.5. Las pruebas widget/navegación/capturas y la suite completa quedan pendientes. No cerrar HU hasta ejecutar con SDK compatible y revisar ambos PR.

## Trabajo en curso — HU-54 (SCRUM-71, 10-Nov-2026)

- Selector claro/oscuro/sistema en Ajustes conectado a `ThemeMode`; repositorio usa GET/PUT de musubi-api y mantiene estado reactivo por cuenta.
- La preferencia por cuenta es la fuente de verdad; no se agregó almacenamiento local. Notificaciones quedan fuera porque Jira no concreta el MVP.
- Verificación final (10-Nov-2026) con Flutter 3.47.7/Dart 3.13.5: `flutter pub get` pasó; `flutter analyze --fatal-infos --fatal-warnings` sin issues; `dart format --output=none --set-exit-if-changed .` sin cambios; suite completa 470/470. `critic` PASS (15 archivos, 0 avisos). `pub get` avisó que 15 paquetes tienen versiones más nuevas incompatibles con las restricciones actuales; no se cambiaron dependencias. Los ajustes finales de formato y pruebas quedan sin commit. Sin push.

Bitácora viva: estado, decisiones con su porqué y errores a evitar. Reglas de mantenimiento en `AGENTS.md` §2. Las lecciones permanentes viven en `specs/phase-00-constitution/00-04-lessons-learned/spec.md`.

## Estado actual (13-Nov-2026)

- **En Google Play:** `0.10.0+12` a la prueba cerrada el 13-Nov-2026 (SCRUM-87): calificar y "Opiniones" (HU-27, HU-45), "Vendidos" con mis ventas (HU-26) y avisos de solicitudes (HU-19, HU-30), con la API `0.5.0-alpha.27` en producción (`infra-up` del 13-Nov-2026). Las calificaciones caben en "Otro contenido generado por el usuario" (ya declarado). Antes: `0.9.0+11` (12-Nov-2026) con HU-24, HU-25, HU-05 y HU-50.
  - **Antes de enviar la revisión en Play Console:** "Seguridad de los datos" declara el ID de instalación de Firebase (`docs/play/README.md`).
  - Notas en `docs/play/whatsnew/whatsnew-es-419`; descripción y "Seguridad de los datos" en `docs/play/README.md` (**se pegan a mano en Play Console**). Desde `0.7.0` se declara que los mensajes se comparten con Google (Gemini) cuando alguien pide "Resumir acuerdo".
- **API en producción:** `0.5.0-alpha.27`, esquema 21 (`infra-up` del 13-Nov-2026). La matriz está en `docs/versionado.md`.
- **HU-31 (push):** en `main` (#52), con la API `0.5.0-alpha.18`. Proyecto de Firebase `musubi-2a78e` listo y secreto `GOOGLE_SERVICES_JSON_B64` en el repo (11-Nov-2026).
- **HU-24 (aceptar y actualizar pedidos):** app en `feature/SCRUM-43-aceptar-actualizar-pedidos`, con la API `0.5.0-alpha.20` (musubi-api #72). Ver T41.
- **HU-05 (perfil del vendedor):** fila compartida `0.5.0-alpha.22` de musubi-api (`alpha.21` quedó para HU-50, fusionada antes) en `docs/versionado.md` (esquema 19, el de HU-24/#72; la API se rebasa antes del merge); la app está en `feature/SCRUM-34-perfil-publico` con T2–T6 hechos, versión `0.8.0+10` (se publica en el siguiente lote) y spec en “Borrador con evidencia” (ver T43); faltan el revisor y el PR.
- **Push verificado en un celular real (11-Nov-2026)** con la llave nueva de Firebase. El fallo anterior era de la API: llave en otra región, guardada en varias líneas y revocada.
- **HU-27/HU-45 (calificar):** app en `feature/SCRUM-46-calificaciones` con la API `0.5.0-alpha.25` (`db/020`). Ver T46.
- **HU-25 (mis pedidos):** app en `feature/SCRUM-44-mis-pedidos` con la API `0.5.0-alpha.23` (fila compartida). Ver T44.
- **Siguiente:** desplegar la API (`alpha.20` a `alpha.23` juntas) y probar HU-24, HU-50, HU-05 y HU-25 en el celular. Sprint 4: 9 al 20 de noviembre.
- **HU-07 (Kazumi):** API y app en `main` (#50).
- **HU-08 (app):** PR #51, rebasado sobre `main` el 11-Nov-2026 sin los commits de HU-07 (la HU-07 fusionada era idéntica).
- **HU-53 (favoritos, Eliuht):** PR #44 (app) y musubi-api #62 (API `0.5.0-alpha.14`, esquema 13). Al traer main, la API pasó de `alpha.13` a `alpha.14` porque HU-14 ya la usaba. La app se publica después de desplegar esa API.

## T60 — Gestionar categorías (16-Nov-2026, SCRUM-64, HU-41, Kazumi)

**Qué se hizo**
- `Ajustes` → "Administración" → "Categorías" (`AdminCategoriesScreen`, solo con el rol `admin`): la lista con "Activa" o "Desactivada", "Agregar categoría" y, al tocar una, "Editar categoría" con el nombre y "Desactivar" (con confirmación) o "Activar".
- `AdminRepository.categories`, `createCategory` y `updateCategory` sobre las filas "M-14" de la API `0.5.0-alpha.39` (fila compartida en `docs/versionado.md`).
- `refreshCategories` también invalida `categoriesProvider` y `sellCategoriesProvider`: `Vender-3`, "Filtrar" e "Intereses" ven el cambio.
- Pruebas: +9 (809 en total). `flutter analyze` 0, formato sin cambios, critic PASS y `check_shared_sections` OK.

**Decisiones (para revisar)**
- Una fila más en "Administración" y no una pestaña de `AdminScreen`.
- Sin maqueta: tarjetas de "Administración" y la hoja `MusubiPanel`.
- No se borran ni se reordenan (decisión de la API).

**Errores a evitar**
- En las pruebas, un record con un `Map` adentro no se compara por valor: `expect((a, {'x': 1}), ('a', {'x': 1}))` falla. Compara el mapa en su propio `expect`.

**Pendiente**
- PR apilado sobre #78 (HU-39/40): al fusionarlo, rebasar con `git rebase --onto origin/main feature/SCRUM-62-moderacion`.
- Probar en el celular con la API `0.5.0-alpha.39` desplegada.

## T59 — Moderar reportes y suspender cuentas (16-Nov-2026, SCRUM-62 y SCRUM-63, HU-39 y HU-40, Kazumi)

**Qué se hizo**
- `Ajustes` → "Administración" → "Reportes y cuentas", solo con el rol `admin`. `AdminScreen` tiene tres pestañas:
  - "Abiertos" y "Revisados": cada reporte abre una hoja con lo reportado, quién reportó, el detalle y la persona responsable con sus procedentes. Si sigue abierto, trae una nota interna y "Retirar publicación" / "Es procedente" / "Marcar como atendido" o "Descartar".
  - "Suspendidas".
- "Cuenta" (`AdminAccountScreen`) muestra los procedentes, "Se sugiere suspenderla" con 3 (RN-27), el historial (RNF-04), "Suspender cuenta" con motivo obligatorio y "Reactivar cuenta" con confirmación.
- `SessionTokens.isAdmin` / `rolesOf` leen el `role` del access token. Filas "M-14" en `ApiPaths` (API `0.5.0-alpha.38`, fila compartida en `docs/versionado.md`; al traer `main` se renumeró de `alpha.37`, que tomó HU-51).
- Pruebas: +13 (800 en total, ya con HU-51). `flutter analyze` 0, formato sin cambios, critic PASS y `check_shared_sections` OK.

**Decisiones (para revisar)**
- El rol sale del JWT y no de lo guardado: la app solo guarda los tokens, y el rol se actualiza en cada renovación. Mostrar de más no abre nada, porque la API responde 403.
- La maqueta no tiene estas pantallas: se armaron con las pestañas de `Notificaciones`, las tarjetas de `Ajustes` y las hojas de `reportSheet`.
- Retirar una publicación pide confirmación. Descartar no la pide.

**Errores a evitar**
- `MusubiIcons` no tiene `undo`; para reactivar se usa `refreshCw`.
- `FutureProviderFamily` viene de `package:flutter_riverpod/misc.dart`.

**Pendiente**
- Probar en el celular con una cuenta en `Admin:Emails` después de desplegar la API `0.5.0-alpha.38`.
- La versión de la app no sube: se publica en el siguiente lote.

## T58 — Comparar opciones y "Avísame" (16-Nov-2026, SCRUM-70, HU-51)

**Qué se hizo**
- "Compara antes de comprar" en `Producto` (con sesión, después de quien vende): la barra "Este modelo en UTTT" con su veredicto, "Ordenar por" (Para ti, Reputación, Ventas y Precio) y hasta 5 opciones con lugar, insignias, "Mismo modelo", diferencia de precio y quien vende. "Ver todas las calculadoras" abre la búsqueda con la categoría.
- "Avísame" ↔ "Te avisaremos" en una agotada ajena; sin cuenta, la hoja "Te avisamos si vuelve" (`AccountGateMotive.alert`, `AlertArt`). "Ver parecidos" baja al comparador. El aviso `back_in_stock` en "Coincidencias".
- API `0.5.0-alpha.37` (fila compartida en `docs/versionado.md`); la app no sube su versión (se publica en el siguiente lote).

**Decisiones**
- De la usuaria (16-Nov-2026): la regla de la maqueta para "similar", las dos secciones en `Producto` y el aviso se usa una vez.
- El orden se calcula en la app con `compareVals` de la maqueta; los valores esperados de las pruebas salen de correr esa función en Node con la Casio de Valeria.
- El promedio va en pesos cerrados ("$443") y el aviso breve sube 97 para no tapar la barra.

**Evidencia (16-Nov-2026):** format 0 · analyze 0 · `flutter test` 787 · critic PASS. Capturas lado a lado con la maqueta (Edge sin ventana con `#sesion.Producto` y un script que desplaza a `#titulo-compara`): el comparador y la pestaña "Precio" coinciden.

**Pendientes**
- T5: prueba en el celular con la API desplegada.

**Errores a evitar**
- `IntrinsicHeight` sobre un `Wrap` truena ("RenderWrap does not support intrinsics"): la foto de la opción va con `Positioned` junto a la columna de texto.
- `List<double>` no se reduce con un cierre `(num, num) => num`: en tiempo de ejecución falla el tipo.
- El aviso breve sale sobre la barra fija de `Producto`; sin `bottomOffset` tapa el botón y el segundo toque no llega.
- En la maqueta, `APP` y `go` no son globales: para una escena hay que navegar con clics.

## T57 — Apartar un producto y verificar con QR o código (15-Nov-2026, SCRUM-74, HU-52)

**Qué se hizo**
- `Apartar` (hoja desde "Apartar" y "Apártalo 24 h sin pagar" de `Producto`): tres horas de `PickupSlots` y los puntos del campus; al apartar abre `Apartado-listo` (boleto rojo con el QR de `qr_flutter`, "O DICTA TU CÓDIGO", punto, hora y "Vence en 24 h"; "Cancelar apartado" con confirmación).
- `Mis-apartados` ("Yo aparté" con "Mostrar mi QR"; "Me apartaron" con "Verificar comprador") y la tarjeta oscura "Mis apartados" de `Perfil`.
- `Verificar-comprador` (oscuro): "Escanear QR" con `mobile_scanner` o "Escribir código" (dice cuántos intentos quedan); `Apartado-verificado` con la carrera y la calificación de quien compra y "Confirmar entrega" (crea el pedido completado en la API).
- Aviso con destino `reservation`. Android: `CAMERA`, la cámara no requerida y ML Kit sin empaquetar.
- API `0.5.0-alpha.36` (musubi-api, misma rama). La app no sube su versión: se publica en el siguiente lote de Play.

**Decisiones**
- Usuaria: uno activo a la vez, QR y cámara completos (excepción de 00-01 en el `plan.md` de HU-52, constitución §6) y pedido completado al entregar.
- La cámara va detrás de `qrCameraProvider` (pruebas y capturas sin cámara); `codeFromQr` rechaza el QR de otro apartado sin gastar un intento.
- Las horas se completan desde el final de la ventana de 24 h: la maqueta ofrece "Mañana 10:00 a. m." a las 9:41, que la API rechazaría.

**Errores a evitar**
- `Center` dentro de un `Wrap` ocupa todo el ancho: usar `widthFactor: 1`.
- Un segmento con `AnimatedContainer` sin `alignment` no llena el alto del `Row`.
- `context.pushReplacement` devuelve `void` en esta versión de go_router: no va dentro de `unawaited`.

**Verificación:** format 0 · analyze 0 · `flutter test` 749 · critic PASS · capturas contra la maqueta (`apartar`, `apartado-listo`, `mis-apartados`, `verificar-comprador`, `apartado-verificado`). Falta la prueba en el celular (T5).

## T56 — Pagar por transferencia o en efectivo (15-Nov-2026, SCRUM-72, HU-55)

**Qué se hizo**
- `Pedido-pago`: "Transferencia" se puede elegir (y sale elegida) cuando quien vende tiene cuenta, con el chip verde "Valeria tiene su cuenta registrada". "Así funciona" cambia con la opción y "Ver datos para transferir" abre `Pago-transferencia` (monto, CLABE y concepto con "Copiar"; la referencia).
- `Pago-validando` (quien compra) y `Pago-vendedor` ("Sí, me llegó el pago" / "Todavía no me llega").
- `Pedido-entrega`: la franja "Pago validado · $450". `Pedido-efectivo`: el código de 4 dígitos para quien compra; quien vende lo escribe y se completa el pedido.
- `Cuenta-pagos` desde `Ajustes` ("BBVA ···· 4829"); avisos `transfer_*`; íconos `landmark`, `copy` y `shield`. Fila compartida `0.5.0-alpha.35`.

**Decisiones (con su porqué)** (usuaria, 15-Nov-2026)
- Sin cancelar solo a las 24 h (el dinero ya está con quien vende), solo la CLABE (la tarjeta negra muestra la CLABE) y el comprobante después (`NOTE (HU-55)`: las fotos se sirven públicas).
- Un pedido en efectivo aceptado antes de HU-55 no tiene código: quien compra sigue con "Confirmar entrega".

**Errores a evitar**
- Una pantalla que se abre por `go` (enlace o prueba) no tiene a dónde hacer `pop`: `canPop()` y, si no, `go` a su pantalla de origen.
- `no_adjacent_strings_in_list` y `unnecessary_parenthesis` chocan: el texto largo va en una variable antes de la lista.

## T55 — Apoyo a vendedores (15-Nov-2026, SCRUM-59, SCRUM-60 y SCRUM-61; HU-36, HU-37 y HU-38)

**Qué se hizo**
- `lib/features/seller_support/` (M-12): `SellerSupportRepository` / `HttpSellerSupportRepository` (`/products/mine/slow` y `/products/{id}/demand`), `slowListingsProvider` y `productDemandProvider`.
- `Mis-productos` → "Activos": el panel "Llevan tiempo sin venderse" de la maqueta (`SlowListingsPanel`) arriba de "Tu inventario", con "Publicada hace 34 días", vistas, mensajes y "3 estudiantes la buscan · Ofrécesela". Cierra la `NOTE (HU-11)`.
- Al tocar la tarjeta, la hoja "Ideas para vender más rápido" (precio, descripción y fotos; "Editar publicación"). Al tocar "Ofrécesela", "Quienes la buscan": las solicitudes con "Yo tengo este producto" (abre la hoja de oferta de HU-16 ahí mismo) y cuántas alertas, sin decir de quién (RN-37).
- `Vender-listo`: "2 estudiantes buscan algo similar · Ver solicitudes" (`PublishedDemandCard`). Cierra la `NOTE (HU-18)`.
- Aviso `slow_listing` con `trendingDown` sobre fondo de advertencia; destino `my_products` → `Mis productos`. Fila compartida `0.5.0-alpha.33`.
- Capturas: `mis-productos`, `ideas-vender`, `ideas-ia` y `quienes-la-buscan`; `vender-listo` ya trae la tarjeta.
- Las ideas con IA van en su propia PR (la #71 ya estaba fusionada) con la fila compartida `0.5.0-alpha.34`.
- Ideas con IA (criterio de SCRUM-60 del 13-Nov-2026, agregado a la misma PR a petición de la usuaria): en la hoja, "Nombre y descripción con IA" → "Proponer con IA" (`POST /products/{id}/ideas`, 30 s) → "Usar en mi publicación" abre la edición con el nombre y la descripción ya escritos (`EditListing`). Sin IA, el mensaje de la API, las ideas predefinidas y "Intentar de nuevo".

**Decisiones (con su porqué)** (usuaria, 15-Nov-2026)
- Una tarjeta por producto (hasta 3 y "Ver los N"); las ideas en una hoja al tocar la tarjeta (la maqueta no tiene pantalla para ellas); el aviso una sola vez.
- La IA solo a petición y nada se guarda solo: "Usar" llena el borrador de edición y quien vende guarda (RN-38, RNF-06). El bloque va debajo de las ideas predefinidas para que lo primero siga siendo lo de la maqueta.
- "Yo tengo este producto" se abre sobre `Mis productos` en lugar de ir al tablero: no se apila una rama del shell sobre una pantalla completa y la persona no pierde su lugar.

**Errores a evitar**
- En las pruebas la fuente es Ahem (cada letra es un cuadro): una fila de textos cortos sin `Expanded` se desborda aunque en el teléfono quepa. Usa `Wrap` para chips o datos sueltos ("96 vistas · 0 mensajes").
- La spec ligera decía que HU-36/38 no tenían pantalla: antes de diseñar, busca los textos en la maqueta (`Mis-productos`, `Notificaciones` y `Vender-listo` sí los traen).
## T55 — Reseña tras el primer pedido (14 y 15-Nov-2026, SCRUM-107, HU-67)

**Qué se hizo**
- `specs/m08-orders/HU-67-resena-primer-pedido/` con `spec.md`, `plan.md` y `task.md`; fila HU-67 en `docs/trazabilidad.md` (total 59, "Por asignar: 4").
- Decisiones de la usuaria: canal nativo `musubi/review` + Play Core `review:2.0.2` (sin paquete Dart ni cambio de `pubspec.yaml`), comprador y vendedor, y la X cuenta como "Ahora no".
- 90 días por dispositivo en `flutter_secure_storage`; solo se guarda la fecha si Play aceptó el flujo. Sin cambio de API: `GET /orders/{id}` ya da el estado y `Calificar` ya existe (HU-27/45).
- Medido: Flutter 3.47.7 / Dart 3.13.5; Play Core `review` 2.0.2 (última en Maven al 18-Oct-2024); `in_app_review` 2.0.12 descartado por su buildscript AGP 8.7.3/Kotlin 2.1.0 contra AGP 9.1.0/Kotlin 2.4.0.
- Implementación: `lib/core/platform/app_review.dart` (servicio, store de 90 días y `ReviewPrompter`), canal `musubi/review` en `MainActivity.kt` + Play Core 2.0.2, y enganche en `RateScreen` (enviar, "Ahora no" y X; no en `ratings.already_rated`/`expired`).
- Evidencia del 15-Nov-2026: `flutter test` 711/711 (16 nuevas, rebasado sobre `origin/main` con HU-12), analyze 0, format 0, critic PASS (19 archivos), APK debug `√ Built`; `aapt2`: `com.musubi.app`, `targetSdkVersion:'36'` y sin permisos nuevos.
- `security-reviewer` PASS (0 bloqueantes; W1 "falla el envío y luego X" corregido con `_ratingFailed`, W2 X deshabilitada mientras envía, W3 `try/catch` dentro del listener nativo; W4: el test de permisos no ve el manifiesto fusionado, se cubre con `aapt2` en release).
- `traceability-clerk` OK (segunda pasada, sin drift bloqueante); después se agregó la prueba de W2, con el conteo final medido de 711/711 (16 nuevas).
- 16-Nov-2026: rebasado sobre `origin/main` con HU-55 y HU-52 (conflictos solo de documentos: se conservaron las dos filas de la constitución §6, los dos registros de 00-01 y T57 junto a T55). `flutter test` 765/765, analyze 0, format 0, critic PASS; el total de `docs/trazabilidad.md` se corrigió a S5: 10 · Por asignar: 2.

**Pendientes**
- T5–T6: prueba manual en pista interna y PR. Sin esa prueba no se marca "Aprobado".
- `NOTE (HU-67)`: "primer pedido" se mide por el primer aviso en el dispositivo; el conteo exacto necesitaría `GET /orders/mine?tab=completed` o un campo de la API.

**Errores a evitar**
- No es una pantalla de la maqueta: la hoja la pinta Google Play y no se puede automatizar; en local no aparece.
- No marcar la fecha de 90 días cuando Play no está disponible o falla: se debe poder reintentar.
- No abrir la reseña en un pedido pendiente, confirmado o cancelado; se comprueba `OrderStatus.completed`.

## T54 — Guardar una búsqueda sin resultados (14-Nov-2026, SCRUM-51, HU-12)

**Qué se hizo**
- `Busqueda-vacia` igual a la maqueta (`SearchNothingFound`): ilustración con "SE BUSCA", "No encontramos lo que buscas", "Nadie en la UTTT ha publicado «…». Pídelo y te avisamos.", "Publicar lo que necesito" (abre `Necesidad-1` con el nombre ya escrito), "Avísame cuando aparezca" (→ "Te avisaremos cuando aparezca" en verde) y "Prueba con" (cada palabra de la búsqueda, si son dos o más). Sin sesión, la hoja "Crea tu cuenta".
- `Ajustes` → Preferencias → "Mis alertas" (`/ajustes/alertas`, `SavedSearchesScreen`): lo buscado, sus filtros, "Vence el …" y "Quitar".
- `SavedSearchRepository` / `HttpSavedSearchRepository` (`/saved-searches`), `mySavedSearchesProvider`; aviso `saved_search_match` con campana. Fila compartida `0.5.0-alpha.32`.
- Capturas: `busqueda-vacia`, `busqueda-vacia-alerta` y `mis-alertas`.

**Decisiones (con su porqué)** (usuaria, 14-Nov-2026)
- 30 días; "Mis alertas" en Ajustes (la maqueta no tiene pantalla); la alerta pide todas las palabras y los filtros.
- "Prueba con" no tiene datos en la maqueta (son fijos): se usan las palabras de la búsqueda.

**Errores a evitar**
- Una fila nueva en `Ajustes` empujó "Privacidad" fuera de la pantalla de 800×600 de `delete_account_flow_test`: las pruebas de pantallas completas usan el tamaño de un teléfono (1170×2532 a 3x).
- `Center` dentro de un `SizedBox` de alto fijo ocupa todo el ancho: en un `Wrap`, usa `Align(widthFactor: 1)`.

## T53 — Coincidencias para quien busca (14-Nov-2026, SCRUM-40 y SCRUM-47, HU-18 y HU-29)

**Qué se hizo**
- `Necesidad-publicada`: "Ya coinciden con lo que buscas" ya no usa la búsqueda de HU-09; pide `GET /wanted/{id}/matches` (`wantedMatchesProvider`, `WantedRepository.matches`). Exacta y dentro del presupuesto: "Dentro de tu presupuesto"; exacta hasta 20 % arriba: "Arriba de tu presupuesto"; parecida: "Modelo parecido" (`MatchFit`). Si falla, la sección no sale.
- Avisos: `NotificationTarget.product` (HU-29, `product_match`) abre la publicación; ícono de lupa.
- Fila compartida `0.5.0-alpha.31` (API: esquema 24). Pruebas: +2 y dos reescritas. Captura `necesidad-publicada` con las tres de la maqueta.

**Decisiones (con su porqué)** (usuaria, 14-Nov-2026)
- Exactas y parecidas; el aviso como HU-19. "Ya hay 3 publicaciones parecidas" de `Necesidad-1` sigue con la búsqueda de HU-09 (antes de publicar no hay solicitud que consultar).

## T52 — Bug: mi perfil desde una publicación mía (14-Nov-2026, SCRUM-114)

- **Causa:** desde una publicación propia, `Producto` hacía `context.push(AppRoutes.profile)`. `Perfil` es una rama de la barra (`StatefulShellRoute`); si la barra ya estaba debajo (se llega desde Inicio o Mis productos), el Navigator reservaba dos veces la misma llave (`'!keyReservation.contains(key)'`) y en la versión de Play eso se ve como pantalla gris. La prueba vieja entraba al producto con `go` directo, sin la barra debajo, y por eso pasaba.
- **Arreglo:** también la publicación propia abre `Perfil-vendedor` (`/vendedor/<mi id>`, fuera de la barra). Con mi id es "Así te ven los demás": sin "Seguir" ni "Mensaje", con mis publicaciones y mis "Opiniones". En `Perfil`, la calificación (`profile-ratings`) abre esa vista directo en "Opiniones" (`SellerProfileOrigin.myOpinions`).
- **Error a evitar:** nunca `push` a una ruta de una rama de la barra desde una ruta de pantalla completa; usa `go` o una ruta fuera de la barra. Las pruebas de navegación deben llegar por el camino real (Inicio → detalle), no con `go` directo.
- Pruebas: +3 y una reescrita (683 con HU-18 y HU-29 de `main`). Captura `perfil-propio`.

## T51 — Populares y recién publicados al actualizar con main (14-Nov-2026, SCRUM-69, HU-49, Alejandro)

- **No compilaba:** al traer `main` se coló una ruta vieja de `/notificaciones` (`UpcomingSection` con `MusubiIcons` sin importar). Se quitó: `main` ya tiene `NotificationsScreen`.
- **"Populares" es secundaria, como "Se busca":** `HttpCatalogRepository._popular` regresa `[]` si el ranking falla. La API en producción (`alpha.27`) lee `/products/popular` como un detalle y responde 404; antes eso tiraba todo `Inicio`.
- Fila compartida `0.5.0-alpha.30` (API #96), después de la `alpha.29` de HU-66. `flutter test` 679 (con HU-66), analyze 0.

## T50 — Elegir mis intereses (14-Nov-2026, SCRUM-106, HU-66, Kazumi)

**Qué se hizo**
- "¿Qué te interesa?" (`InterestsScreen(onboarding: true)`, `/intereses`): sale al tocar "Empezar a explorar" en `Verificacion-lista`, con las categorías del campus como `NeedChip`. "Continuar" guarda lo elegido y "Ahora no" no guarda nada; las dos siguen a donde iba la persona (`returnPathProvider`).
- `Ajustes` → Preferencias → "Mis intereses" ("Sin elegir", "1 categoría", "N categorías") abre la misma pantalla con lo guardado (`/ajustes/intereses`).
- `InterestsRepository`/`HttpInterestsRepository`, `myInterestsProvider` y `ApiPaths.myInterests` (filas `musubi-api:HU-66`, API `0.5.0-alpha.29`; `alpha.28` quedó para HU-35, fusionada antes).
- Pruebas: +11 (676 en total, con HU-35). Capturas: `intereses` y `mis-intereses`.

**Decisiones (con su porqué)**
- **La maqueta no tiene la pantalla:** se armó con `AuthLayout` (como `Verificacion-lista`), `NeedChip` (`Necesidad-1`) y `SettingsRow`. El diseño lo revisa la usuaria.
- **Va después de `Verificacion-lista`, no en su lugar:** no se le quitan pantallas a la maqueta (lineamiento 4).
- **Se muestra una vez:** quien la salta la encuentra en `Ajustes`; la API no guarda si ya se vio.

**Errores a evitar**
- **`context.pop()` falla si la pantalla se abrió con `go`** (lo detectó la prueba que abre `/ajustes/intereses` directo): se usa `canPop()` y, si no, `go(AppRoutes.settings)`.
- **Los datos de muestra de las capturas no tienen `laptops`:** sus slugs son `calculadoras`, `libros`, `tecnologia`, `laboratorio` y `dibujo`.
- **Un paso nuevo después de verificar cambia dos pruebas viejas** (`auth_flow_test` y `visitor_flow_test`): ahora tocan "Ahora no".

## T49 — Ver productos recomendados (14-Nov-2026, SCRUM-58, HU-35)

**Qué se hizo**
- `lib/features/recommendations/`: `RecommendationRepository` (`forYou`, `similar`), `HttpRecommendationRepository`, `forYouProvider` y `similarProductsProvider`. En modo demo, `EmptyRecommendationRepository`.
- `Inicio` (con sesión): "Recomendado para ti" (título de la guía de estilo) entre "Se busca" y "Publicaciones recientes", con `RecentTile` de 156 de ancho en fila horizontal. Cargando, con error o vacía, no ocupa lugar.
- `Producto`: "Productos parecidos" al final; "Ver parecidos" de una agotada baja hasta ellos (`Scrollable.ensureVisible`) o avisa si no hay.
- `Privacidad` → "Tus datos": "Recomendaciones según tu actividad" (`recommendationsPreferenceProvider`). El aviso de privacidad ya la prometía como finalidad adicional rechazable; apagarla borra el historial en la API.
- Pruebas: +13 (665 en total). Capturas: `inicio-para-ti` y `producto-parecidos`.

**Decisiones (con su porqué)** (usuaria, 13-Nov-2026)
- Inicio + Producto; señales: ver, favorito, chat y compra; 90 días.
- **El interruptor manda el tema actual:** la API pide `theme` en cada `PUT /profiles/me/preferences`.
- **Aviso de privacidad y Play:** se detalla qué se guarda y por cuánto; en el siguiente lote, "Personalización" en "Interacciones con la app".

**Errores a evitar**
- Una fila al final de un `SingleChildScrollView` no puede subir hasta arriba con `ensureVisible`: la prueba compara contra la posición anterior.
- Si la sección de abajo no se mueve igual que el bloque con `Transform.translate`, queda un hueco.

## T48 — Avisos de solicitudes (13-Nov-2026, SCRUM-41 y SCRUM-48, HU-19 y HU-30)

**Qué se hizo**
- HU-30: el aviso de una oferta (`target: wanted`) abre `Mis-solicitudes` con esa solicitud elegida, en su pestaña (`AppRoutes.myWantedRequest`, `?solicitud=`), con sus ofertas.
- HU-19: destino nuevo `NotificationTarget.wantedBoard` (`wanted_board`): abre el tablero y "Yo tengo este producto" de esa solicitud (`AppRoutes.wantedOffer`, `?ofrecer=`; `WantedRepository.get`). Si ya no está activa: "Esta solicitud ya no está activa.".
- Íconos de la maqueta: `wanted_match` con el megáfono de "Se busca" en rosa; `offer_closed` con la X en gris y sin destino (`none` → `unknown`).
- Pruebas: +4 (652 en total). Capturas: `notificaciones` (con el aviso de la maqueta de las 7:40 p. m.) y `notificaciones-coincidencias`.

**Decisiones (con su porqué)** (usuaria, 13-Nov-2026)
- Las reglas de "compatible", el límite de 3 al día y avisar al cerrar viven en la API (`musubi-api:HU-19`, `HU-30`).
- **Rutas con parámetro en lugar de pantallas nuevas:** la maqueta no tiene una pantalla de "una solicitud"; el tablero y `Mis-solicitudes` ya muestran todo.

## T47 — Consultar mi historial de ventas (13-Nov-2026, SCRUM-45, HU-26)

**Qué se hizo**
- "Vendidos" de `Mis-productos`: arriba, la tarjeta con el número y el total real de mis ventas completadas (`GET /orders/sales`, `salesProvider`). Luego una fila por venta con foto, nombre y "$900 · 10 nov · 2 piezas · Ana Sofía Ramírez"; al tocarla, "Tu venta". Al final, lo marcado como vendido a mano ("· Marcado a mano").
- "Vendidos (n)" suma las ventas y lo marcado a mano. "Ver más" trae primero las ventas que faltan y después lo marcado a mano.
- `OrderRepository.sales`, `SalesPage` y `ApiPaths.orderSales`; el fake (`FakeOrderRepository.sales`) pagina igual que la API.
- Pruebas: +5 (648 en total). Captura: `mis-productos-vendidos` (una venta y una marcada a mano).

**Decisiones (con su porqué)** (usuaria, 13-Nov-2026)
- **El historial va en "Vendidos" de `Mis-productos`** y lo marcado a mano sigue apareciendo, sin comprador.
- **La tarjeta solo cuenta los pedidos completados:** lo marcado a mano no tiene un monto real, así que no se suma. Sin ventas completadas no hay tarjeta. Es el mismo número que "Ventas" del perfil.

**Errores a evitar**
- `tool/screenshots_test.dart` no crea la carpeta de `SHOTS`: hay que crearla antes.

## T46 — Calificar al terminar un pedido (12-Nov-2026, SCRUM-46 y SCRUM-50, HU-27 y HU-45)

**Qué se hizo**
- `Calificar` (`RateScreen`, `/pedido/:id/calificar`), como la maqueta: estrellas, "¿Qué destacas?" con los chips de la otra parte, comentario opcional, "Enviar calificación" (a Inicio con el aviso) y "Ahora no".
- "Tu pedido": al confirmar la entrega que lo completa se abre `Calificar`; completado y dentro del plazo muestra "Calificar a Diego"; ya calificado, "Ya calificaste a Diego.".
- `Perfil-vendedor`: "Opiniones" con las tarjetas de la maqueta y "Ver más"; "A tiempo" con el porcentaje.
- Pruebas: +22 (643 en total). Capturas: `calificar` y `perfil-vendedor-opiniones`.

**Decisiones (con su porqué)** (usuaria, 12-Nov-2026)
- **Un solo promedio**, **7 días** para calificar, **"A tiempo" con "Puntual"** y **chips propios de quien compra** (Pagó lo acordado en lugar de Como se describió y Precio justo).
- **Los chips empiezan sin marcar:** la maqueta los muestra marcados como ejemplo; marcarlos de antemano inclinaría la calificación.

**Errores a evitar**
- Un `Center` dentro de un `Wrap` se estira a todo el renglón: cada chip quedaba en su propia línea. Usar una `Row` con `mainAxisSize.min`.
- Un aviso abierto tapa los botones de abajo de la pantalla siguiente: al pasar a `Calificar` se quita el de "Listo".
- Las pruebas usan una fuente más ancha: una fila de textos fijos sin `Flexible` se desborda a 360 de ancho.

## T45 — Mantenimiento de los workflows (12-Nov-2026, SCRUM-97)

- `release-play` usa `tracks` (el `track` de `upload-google-play` está obsoleto y daba un aviso en cada publicación).
- `ci-pr.yml` y `release-play.yml` usan `ubuntu-24.04`, no `ubuntu-latest` (cambiará a Ubuntu 26).
- La fila compartida `0.5.0-alpha.24` es de la API (tope de 10 piezas al liberar un pedido); la app no cambia de versión.

## T44 — Consultar mis pedidos (12-Nov-2026, SCRUM-44, HU-25)

**Qué se hizo**
- "Mis pedidos" de `Perfil` (maqueta): mis tres compras más nuevas con foto, línea gris, píldora del estado y "Ver todos" (`RecentOrdersSection`).
- `MyOrdersScreen` (`/mis-pedidos`): pestañas Activos, Completados y Cancelados con sus números, "Ver más", vacíos y error. Tocar un pedido abre "Tu pedido".
- `OrderRepository.mine` (`GET /api/v1/orders/mine`), `MyOrdersTab`/`MyOrdersCounts`/`MyOrdersPage` y `Order.updatedAt`.
- Pruebas: +16 (624 en total). Capturas: `perfil` (con los pedidos de la maqueta) y `mis-pedidos`.

**Decisiones (con su porqué)** (usuaria, 12-Nov-2026)
- **Solo mis compras:** Jira dice "como comprador"; las ventas son de HU-26 (los `NOTE` de "Vendidos" pasaron a HU-26).
- **Pestañas por estado** en "Ver todos": la maqueta no tiene esa pantalla; se arma con las pestañas de `Mis-productos`.
- **Cancelado en gris con `circle-x`:** la maqueta no tiene esa píldora.

**Errores a evitar**
- `OverflowBoxFit` no existe en esta versión de Flutter, y un `OverflowBox` dentro de un `Row` recibe ancho infinito. Para un enlace de 44 sobre un renglón de 24, usar un `Stack` con el enlace en `Positioned`, dentro de los límites del `Stack` para que reciba el toque.
- Un `ListView` construye las filas de forma diferida: en una prueba no se cuentan 20 filas a la vez; se usa `scrollUntilVisible`.
- Todo harness que abra `Perfil` necesita `orderRepositoryProvider` falso (ya está en `ProfileHarness`).

## T42 — Manejar la cantidad disponible (12-Nov-2026, SCRUM-67, HU-50)

**Qué se hizo**
- "Cambiar piezas" en el menú de `Mis-productos`: una hoja con el selector de `Vender-4` (0 a 10) y "Guardar".
- "Reponer" en cada fila de Agotados (la deja con 1 pieza), con el botón y el aviso de la maqueta.
- `QuantityRow` pasó a `quantity_row.dart` (con `min`, `note` y `margin`) y lo usan `Vender-4` y la hoja.
- `ListingsRepository.setStock` y `ApiPaths.productStock`. Pruebas: +4; 569 en total. Capturas: `cambiar-piezas` y `mis-productos-agotados`.

**Decisiones (con su porqué)** (usuaria, 12-Nov-2026)
- **Menú y "Reponer":** el menú es lo que pidió el PO y "Reponer" es lo que muestra la maqueta. Una sola petición por cambio, no una por toque.
- **La hoja aclara que las apartadas en un pedido ya no cuentan** (HU-24).

**Errores a evitar**
- **Un heredoc largo en Bash vuelve a fallar** ("unexpected EOF"): los archivos de documentación se escriben con la herramienta de archivos o con un script en el scratchpad.

## T43 — Specs y datos del perfil del vendedor (11-Nov-2026, SCRUM-34, HU-05)

**Qué se hizo**
- `specs/m02-profile/HU-05-perfil-publico/spec.md`, `plan.md` y `task.md` completos, sobre `feature/SCRUM-34-perfil-publico`.
- Se verificó que `musubi-app` está al día con `origin/main` y que `musubi-api` está al día con `feature/SCRUM-34-perfil-publico` (hoy `0.5.0-alpha.22`).
- **T2 (datos):** `PublicProfile` con `campusShortName`, `memberSince` y `term`; `HttpProfileRepository.publicProfile` los parsea; `CatalogRepository.sellerListings`/`HttpCatalogRepository` leen `GET /products?sellerId=&hideSoldOut=true&limit=20&page=`; `DemoCatalogRepository` y `FakeCatalogRepository` lo implementan.
- **T3 (estado):** `publicProfileProvider` compartido (deja de tragarse el error y `product_screen.dart` usa `.value`) y `sellerListingsProvider` para la primera página; `FakeProfileRepository.failPublicProfile` y `FakeCatalogRepository.failSellerListings` para los estados de error.
- **T4 (pantalla y entradas):** `SellerProfileScreen` (`Perfil-vendedor`) con cabecera, pestañas, publicaciones activas y “Ver más” por cursor, opiniones vacía y estados de carga/error/404; ruta `/vendedor/:id` con guardia de sesión; entradas desde la tarjeta del vendedor en `Producto` (mi publicación va a `Perfil`) y desde “Ver perfil” en `Chat-Valeria`; `MusubiTopBar` recorta nombres largos.
- **T5 (evidencia):** escenas `perfil-vendedor`, `perfil-vendedor-sin-calificaciones` y `perfil-vendedor-vacio` en claro y oscuro; `RecentTile.showSeller` para no repetir el nombre en las tarjetas del perfil; la vitrina de muestra usa `demo-valeria-c` (un id estable por vendedor).
- **T6 (gates):** `critic` PASS (32 archivos), `semgrep` 0 hallazgos, `security-reviewer` PASS tras corregir el parseo tolerante de perfil y vitrina, y `traceability-clerk` OK tras añadir las pruebas de visitante, mi perfil, fallback de `careers`, `NOTE (HU-21)` y el estado de la spec. Spec en “🚧 Borrador con evidencia”.
- Verificación: `dart format` 0, `flutter analyze --fatal-infos --fatal-warnings` 0, `flutter test` 596/596 (4 de perfil, 4 de providers, 13 de pantalla, 4 de vitrina, 1 de la vitrina de muestra, 3 de producto, 1 de chat y 1 de navegación), `test/versioning_test.dart` 3/3 y las 6 capturas generadas.

**Decisiones**
- **Pantalla igual a la maqueta (revisión del 12-Nov-2026):** se descartó el “enfoque A” (quitar “Seguir”, “Mensaje” y las cifras) porque el lineamiento 4 no permite quitar funciones. “Mensaje” usa `SellerProfileOrigin` (regresa al chat o abre el de la publicación); “Seguir” y “Compartir” avisan que llegan pronto; “A tiempo” va con “—”.
- **La versión de la app no sube por HU:** se regresó `0.9.0+11` a `0.8.0+10` y se quitó su fila de `docs/versionado.md` (que además rompía la sección compartida con la API). La app se publica en lotes.
- **`sellerListings` en `CatalogRepository` (M-04):** la ruta es la vitrina y `ProductPage` ya vive ahí; M-02 solo aporta el perfil.
- **Un solo `publicProfileProvider`:** se mueve de `product_screen.dart` y deja de convertir el error en `null`; la pantalla distingue 404 de red/5xx.
- **Unidad del periodo:** `PublicProfileResponse` no trae `academicTerm`; se toma de `GET /careers` (`careersProvider`) y, si falla, se muestra `9º` sin unidad. No se inventa “cuatrimestre”.
- **Reputación vacía:** “Sin calificaciones” y “Opiniones (0)” con `NOTE (HU-27)` hasta HU-27/HU-45.
- **Paginación:** “Ver más” con cursor; no hay scroll infinito. Si alguien supera 20 publicaciones activas, medir si conviene.

**Errores a evitar**
- No reintentar un `404 profiles.not_found`: es inexistente, de otro campus o bloqueado; solo lleva a “Regresar”.
- No duplicar el mapeo de productos en `ProfileRepository` ni agregar `activeListings` al perfil.
- Una forma inesperada del back se traduce a `ApiFailure`; un `TypeError` deja “Reintentar” en bucle.

## T41 — Aceptar y actualizar mis pedidos (11-Nov-2026, SCRUM-43, HU-24)

**Qué se hizo**
- "Tu venta":
  - "Aceptar pedido" sale atenuado mientras quien compra no elige el pago;
  - "Rechazar pedido" abre la hoja de motivos de quien vende.
- "Tu pedido": "Cancelar pedido" muestra los motivos de quien compra.
- Con el pedido confirmado:
  - quien compra ve "Confirmar entrega" con la nota "Revisa el producto antes de confirmar la entrega.";
  - quien vende ve "Marcar como entregado".
- Avisos según el estado: qué falta, quién canceló y por qué, o completado.
- Íconos de `order_confirmed`, `order_cancelled`, `order_handover` y `order_completed` en Notificaciones. Ícono nuevo `circleX`.
- Capturas `tu-venta`, `pedido-entrega` (claro y oscuro) y `pedido-cancelar`.

**Decisiones**
- **Las acciones viven en `OrderPaymentScreen`.** La maqueta no tiene pantalla de aceptar; se arma con las piezas de `Pedido-entrega` y `Pedido-efectivo`.
- **Elegir el motivo cancela.** Es igual que en "Reportar un problema", y la hoja ya se titula "Rechazar/Cancelar pedido".
- **El texto de cada motivo vive en `CancelReason`.** La API solo guarda el código.

**Errores a evitar**
- `MusubiOptions` llama a `onPick` 160 ms después. En las pruebas, `pumpAndSettle` no avanza ese temporizador, así que hay que usar `pump(200 ms)` (helper `pick` del `_Harness`).
- Los scripts de Python con comillas sueltas fallan en un heredoc del Bash de Claude Code. Escríbelos a un archivo.

## T40 — Modo noche (10 y 11-Nov-2026, SCRUM-71, HU-54, Alejandro)

- Interruptor "Modo noche" en `Ajustes` · "Preferencias" conectado a `ThemeMode`; repositorio usa GET/PUT de musubi-api y mantiene estado reactivo por cuenta.
- La preferencia por cuenta es la fuente de verdad; no se agregó almacenamiento local. Notificaciones quedan fuera porque Jira no concreta el MVP.
- Verificación final sobre `origin/main` actualizado (10-Nov-2026) con Flutter 3.47.7/Dart 3.13.5: `flutter pub get` pasó; `flutter analyze --fatal-infos --fatal-warnings` sin issues; `dart format --output=none --set-exit-if-changed .` sin cambios; suite completa 492/492. `critic` PASS (15 archivos, 0 avisos). `pub get` avisó que 15 paquetes tienen versiones más nuevas incompatibles con las restricciones actuales; no se cambiaron dependencias.
- **11-Nov-2026 (revisión para fusionar):** se trajo `main` (HU-31: `MusubiApp` ahora vigila `pushCoordinatorProvider` y además aplica el tema). El selector de tres opciones se cambió por el interruptor de la maqueta (`DarkModeRow`): muestra el tema que se ve y guarda `dark` o `light`, con el aviso "Modo noche activado" o "desactivado". Volver a "seguir el sistema" no tiene control en la maqueta. Capturas de `ajustes` en claro y oscuro revisadas. La API va en `0.5.0-alpha.19` (`db/018`).

## T39 — Consultar el estado de mis productos (10-Nov-2026, SCRUM-25, HU-08)

**Qué se hizo**
- `Mis-productos` pide cada pestaña a la API (`?tab=`) con sus conteos, y "Ver más" usa el cursor.
- "Marcar como vendido" con el diálogo de la maqueta y "¡Felicidades por tu venta!".
- "Vendidos" con la tarjeta "N ventas · $total" y filas "$precio · 28 sep · Vendido".
- Una vendida solo ofrece "Ver publicación" y "Eliminar".
- `ListingStatus.sold`, `OwnListing.soldAt`, `minePage`, `markSold`, `ApiPaths.productSold` y `dayMonth`.
- Pruebas: +3 del repositorio y +4 de pantalla; 531 en total. Capturas: `mis-productos-vendidos` y `marcar-vendido`.

**Decisiones (con su porqué)**
- **Los conteos los da la API:** antes la app filtraba una sola lista y "Vendidos" siempre decía 0.
- **Se confirma antes de vender:** no se deshace, y la maqueta ya tiene ese diálogo en `Producto`.

**Errores a evitar**
- **Un estado nuevo de la API se lee como su propio estado:** el `switch` tomaba cualquier valor desconocido como activo, y una vendida habría salido en "Yo tengo este producto" y en el Perfil.
- **`shortDate` incluye el día de la semana** ("mar 10 nov"); para "30 sep" está `dayMonth`.

## T38 — Avisos push (11-Nov-2026, SCRUM-49, HU-31)

**Qué se hizo**
- Feature `lib/features/notifications/`: repositorio HTTP, `FirebasePushService`, `PushCoordinator` (registro, baja, tocar un push, snack) y la pantalla `Notificaciones` de la maqueta; la campana de `Inicio` cuenta los no leídos.
- Permiso en contexto (L-16f): `askForPushInContext` al mandar el primer mensaje y al publicar una solicitud.
- Android: canal "musubi", `POST_NOTIFICATIONS`, `firebase_messaging_installation_id_enabled` y el plugin de Google Services solo con `google-services.json`. `release-play` y `ci-pr` lo regeneran del secreto `GOOGLE_SERVICES_JSON_B64` (en la publicación es obligatorio).
- 17 pruebas nuevas.

**Decisiones (con su porqué)**
- **FID en lugar del token:** `firebase_messaging` 17 marca `getToken()` como obsoleto y la guía de Firebase pide no mezclar los dos; la API manda al campo `fid` de HTTP v1.
- **`register()` solo con permiso:** pide el permiso si no lo hay, y aquí se pide en contexto.
- **Al cerrar sesión, `unregister()`:** la sesión ya no existe para llamar a la API; FCM da de baja el ID y la API lo borra al primer envío que falle.
- **Sin Firebase la app sigue igual** (RNF-15): así las pruebas, el CI de PR y un build local no lo necesitan.

**Errores a evitar**
- **`currentConfiguration.uri` no es la pantalla de arriba si se abrió con `push`:** usa `currentPath(router)` (lee el `ImperativeRouteMatch`).
- **El snack de la raíz se pinta en el `Scaffold` del shell:** en las pruebas, un toque sobre su acción cae en el `Scaffold` de `Inicio`; se prueba invocando su acción.

## T37 — Editar o eliminar mis publicaciones (10-Nov-2026, SCRUM-24, HU-07)

**Qué se hizo**
- Menú de cada publicación en `Mis-productos`: "Ver publicación", "Editar", "Pausar publicación" o "Reactivar", y "Eliminar" con el diálogo de la maqueta.
- "Editar publicación": `Vender-2…4` con `editing`, un borrador aparte (`sellEditDraftProvider`) y las rutas `/editar-publicacion…`. "Guardar" y "Guardar cambios" mandan el `PUT`.
- `ListingsRepository`: `update`, `pause`, `resume` y `delete`; `ApiPaths.productPause` y `ApiPaths.productResume`.
- Pruebas: `my_products_manage_test.dart` (7) y 4 más del repositorio HTTP. 524 en total. Capturas: `mis-productos-menu`, `editar-publicacion` y `editar-publicacion-estado`.

**Decisiones (con su porqué)** (de la usuaria, 10-Nov-2026)
- **Pausar entra en el menú** aunque la maqueta no lo tenga: la API ya lo tiene. La pausada sigue en "Activos", con "Pausada" y la foto en gris.
- **Las piezas se ven sin poder cambiarlas al editar:** "Reponer" es de HU-50, y así la edición no pisa el descuento de un pedido.
- **Dos PR apilados:** HU-07 y luego HU-08 (un PR = una HU).
- **Borrador aparte para editar** (como HU-14): editar no pisa un borrador de venta guardado.

**Errores a evitar**
- **Flutter 3.31 beta no corre la app** (pide `>=3.47.7` y Dart 3.13): se dejó `C:\Flutter\flutter` en `stable` 3.47.7, como el CI. El editor puede seguir marcando `new(...)` como error hasta que recargue el SDK; manda `flutter analyze`.
- **Después de elegir una opción de una hoja, `pumpAndSettle` no basta:** la app espera 240 ms antes del siguiente paso. En las pruebas: `pump(300 ms)` y luego `pumpAndSettle`.
- **Las publicaciones de ejemplo de las capturas necesitan `category`:** sin ella, "Editar" se queda en `Vender-3` con "Elige una categoría".

## T36 — Acuerdo con IA (10-Nov-2026, SCRUM-52/53/54, HU-32/33/34)

**Qué se hizo**
- Feature `lib/features/genai/`: modelo, `HttpAgreementRepository` (espera hasta 30 s porque la IA tarda), `agreementProvider`, `AiNoticeStore` y `agreement_sheet.dart` (`Acuerdo-esperando` y `Acuerdo-confirmado`).
- Chat: "Resumir acuerdo" para los dos, el aviso de la primera vez, la hoja mientras la IA lee, el aviso del chat ("Acuerdo · Esperando confirmación (1 de 2)", "Ver acuerdo") y los avisos `kind: notice` centrados. `ChatRealtime.agreementChanges` recarga la hoja abierta y el aviso.
- Sin IA (`genai.unavailable`), quien compra cae al resumen a mano de HU-23 (las pruebas de HU-23 ahora pasan por ahí).
- `OrderRepository.createFromAgreement`; las piezas de HU-23 son públicas (`SummaryField` con `badge`, `QuantityPanel`, `PlacePanel`, `WhenPanel`).
- Aviso de privacidad: la sección "Inteligencia artificial" dice qué sale a Gemini, cómo se filtra y cuánto se conserva.
- Tests 513 (26 nuevos), analyze 0, capturas `acuerdo-esperando` y `acuerdo-confirmado` en claro y oscuro.

**Decisiones (con su porqué)**
- **"Confirmar acuerdo" se ve activo aunque falte algo**, como en la maqueta; al tocarlo avisa qué falta sin llamar a la API.
- **"Descartar propuesta"** no está en la maqueta, pero HU-34 lo pide ("si la rechaza, se descarta").
- **El aviso de la primera vez se guarda en el almacén cifrado** (por dispositivo), como la sesión; no se agregó paquete.
- **La versión del aviso de privacidad sigue en `2026-10`:** subirla obliga a aceptarlo otra vez; lo decide la usuaria.

**Errores a evitar**
- **La fuente de las pruebas es más ancha:** cada `Text` dentro de una `Row` con otro elemento va en `Flexible`.
- **Un `CustomPaint` con `painter` queda debajo del fondo del hijo:** para un borde punteado visible usa `foregroundPainter`.

## T35 — Confirmar la compra (10-Nov-2026, SCRUM-42, HU-23)

**Qué se hizo**
- Feature nueva `lib/features/orders/`:
  - **Datos:** `Order`, `MeetingPoint`, `NewOrder`, `OrderRepository` y `HttpOrderRepository` (filas M-08).
  - **Estado:** `orderRepositoryProvider`, `meetingPointsProvider`, `openOrderProvider(conversationId)` y `orderProvider(id)`.
  - **Pantallas:** `OrderSummarySheet` ("Resumen del acuerdo", con los paneles de cantidad, entrega y fecha) y `OrderPaymentScreen` ("Tu pedido", `Pedido-pago`).
- **Chat:** "Resumir acuerdo" abre el resumen para quien compra; a quien vende se le explica que el pedido lo crea quien compra. Con un pedido abierto, el aviso dice "Pedido #MS-NNNN · Pendiente" y "Ver pedido" lo abre.
- Ruta `/pedido/:id` (con sesión). Íconos nuevos: `mapPin`, `arrowRightLeft`, `banknote`, `package` y `pencil`. Token nuevo: `mutedChip`.
- **Evidencia:** `flutter test` 487/487 (22 nuevas), analyze 0, format 0. Capturas `resumen-acuerdo` y `pedido-pago` (claro y oscuro) comparadas con `Acuerdo-esperando` y `Pedido-pago`.

**Decisiones (con su porqué)**
- **Decisiones de la usuaria (10-Nov-2026):**
  - resumen sin IA desde el chat;
  - lugar de una lista con un detalle libre, y el edificio de la carrera primero;
  - solo efectivo.
- **El resumen es `Acuerdo-esperando` sin lo de IA:** sin el aviso "Propuesta generada con IA" ni "0 de 2". Producto y precio no llevan lápiz porque vienen de la publicación o de la oferta.
- **Transferencia deshabilitada como en la maqueta** ("Valeria aún no registra su cuenta", al 55 %), con efectivo elegido.
- **El paso 3 de "Así funciona" dice "Valeria confirma la entrega y se completa tu pedido"**, porque el código de entrega todavía no existe (HU-55).
- **El chip recomendado lleva solo el nombre y un birrete,** y arriba dice "Primero está el edificio de tu carrera.": "Tecnologías de la Información · Tu edificio" no cabe en un teléfono angosto.
- **`NeedChip` recorta con elipsis:** un nombre largo ya no desborda (en `Necesidad-1…3` no cambia nada).
- **Quien vende ve "Tu venta"** con cómo le pagarán. Aceptar el pedido es HU-24.

**Errores a evitar**
- **Un pedido de prueba en la conversación `c1` cambia el aviso del chat** a "Ver pedido": en las capturas, el de `Pedido-pago` es de otra conversación (`c9`).
- **Las horas del panel dependen de la zona del equipo:** las pruebas eligen "Mañana" a la 1:00 p. m. y comparan `deliveryAt.toLocal()`, para que pasen en el CI (UTC) y en local (UTC-6).

**Pendientes con dueño**
- `NOTE (HU-24)`: lo que hace quien vende.
- `NOTE (HU-25)`: "Mis pedidos" en `Perfil`.
- `NOTE (HU-34)`: la propuesta del acuerdo con IA.
- `NOTE (HU-55)`: transferencia y código de entrega.

## T34 — Favoritos en la app (09-Nov-2026, SCRUM-68, HU-53)

**Qué se hizo**
- **Datos:** `FavoriteStatus`, `FavoriteItem`, `Favorites`, `HttpFavoritesRepository` y `ApiPaths.favorites/favorite` (filas 79–81).
- **Estado:** `favoritesProvider` por `userId`, limpieza al cerrar sesión, protección contra peticiones en vuelo de otra cuenta, `favoriteTabProvider` y fake de pruebas.
- **UI:** corazón en Inicio, Búsqueda y Producto; `FavoritesScreen` con Todos/Disponibles/Agotados, tres estados, vacío/error/recarga; ruta `/favoritos` y mosaico de Perfil con “1 guardado”/“N guardados”.
- **Evidencia:** `flutter test` 454/454, analyze 0, format 0, critic PASS, APK debug compilado y capturas `favoritos`/`favoritos-dark` de 1170×2532.

**Decisiones (con su porqué)**
- **Corazón tras confirmar la API:** no se pinta guardado si el `PUT` falla.
- **`unavailable` se quita sin “Deshacer”:** el `PUT` respondería 404 porque no hay producto.
- **“Agotados” agrupa `soldOut` y `unavailable`:** la tarjeta distingue “Agotado” de “Ya no está disponible”.
- **Tabs con área táctil de 44:** el pill visual mide 38 y el toque 44 (RNF-27).

**Errores a evitar**
- `androidTapTargetGuideline` exige 48; el proyecto usa 44. Para RNF-27 se usa `MinimumTapTargetGuideline(size: Size(44, 44))`.
- Las llaves de los tabs usan `FavoriteTab.name` (`available`, `soldOut`), no las etiquetas en español.
- Los avisos con “Ver”/“Deshacer” dejan un temporizador: hay que avanzar 4 s al terminar el test.
- Un `PUT` en vuelo no debe escribir en el estado de otra sesión: se compara el `userId` antes de aplicar.

**Pendientes y riesgos**
- `NOTE (HU-53)`: tope de 200 sin paginar; el dueño es una HU posterior (spec/task).
- PR #44 abierto; `semgrep`, analyze, critic y test en verde en el CI.
- Falta el revisor de la spec.

## T33 — Specs de favoritos (09-Nov-2026, SCRUM-68, HU-53)

**Qué se hizo**
- Spec detallada de `HU-53` (`spec.md`, `plan.md`, `task.md`): corazón en el detalle y las tarjetas, pantalla `Favoritos` con tabs y los estados `available`/`soldOut`/`unavailable`, y la privacidad RNF-07.
- Contrato enlazado a las filas 79–81 de `musubi-api/docs/endpoints.md` (`GET`, `PUT` y `DELETE /favorites`) y al fixture `favorites.json`; la API local ya lo implementa (`0.5.0-alpha.14`, esquema 13; era `alpha.13` antes de traer main). No hay fake de endpoint; el fake de pruebas vive en `test/helpers/`.
- Se conciliaron las specs que atribuían datos locales a HU-53 (`02-01`, `02-04`, `02-06`, HU-06, HU-09, HU-10, HU-11, HU-13 y HU-50), porque la decisión del 08-Nov-2026 fue sin modo sin conexión.

**Decisiones (con su porqué)**
- **Enfoque B:** `GET /favorites` arma el set de ids; los DTOs de productos no cambian y la vitrina sigue cacheable.
- **Un provider por `userId`:** se limpia al cerrar sesión y no se recarga en cada renovación de token.
- **El corazón cambia al confirmar la API:** no se muestra guardado si el `PUT` falla; el aviso conserva "Ver"/"Deshacer" de la maqueta.
- **"Agotados" agrupa `soldOut` y `unavailable`:** la tarjeta distingue "Agotado" de "Ya no está disponible".

**Pendientes y riesgos**
- Implementación y evidencia en T34: `flutter test` 454/454, analyze 0, critic PASS, APK debug y capturas `favoritos`.
- Semgrep en CI (PASS en el PR #44) y revisor de la spec pendiente.
- La app no se publica antes de desplegar la API `0.5.0-alpha.14`.

## T32 — Editar, cerrar o cancelar mi solicitud (09-Nov-2026, SCRUM-36, HU-14)

**Qué se hizo**
- En una solicitud activa, "Cambiar" abre "Tu solicitud" (`MusubiPanel` con `MusubiOptions` sin marca, como "Más opciones" del chat):
  - "Ver otra solicitud" (si hay más) abre la lista de antes;
  - "Editar solicitud" abre `Necesidad-1…3` con sus datos;
  - "Ya lo conseguí" y "Cancelar solicitud" piden confirmar con `showMusubiDialog`.
- Editar: `NeedProductScreen`, `NeedDetailsScreen` y `NeedBudgetScreen` con `editing: true`:
  - el encabezado dice "Editar solicitud";
  - "Guardar" (arriba) y "Guardar cambios" (en el paso 3) mandan el `PUT`, y la X vuelve a `Mis-solicitudes` sin guardar;
  - con ofertas, el producto queda sin editar, solo sale la categoría elegida y un aviso con candado lo explica.
- En una cerrada, cancelada o vencida, las ofertas se ven sin "Rechazar" ni "Aceptar"; "Abrir chat" sigue.
- `WantedRepository.update`, `close` y `cancel` (filas de `musubi-api:HU-14`).
- Tests 429 · analyze 0 · critic PASS. Escenas `mis-solicitudes-gestionar` y `editar-solicitud`.

**Decisiones (con su porqué)**
- **"Cambiar" gestiona la solicitud:** la maqueta no tiene editar, cerrar ni cancelar. "Cambiar" ya era el control de la solicitud elegida y abre la misma hoja que el chat; así la tarjeta de la maqueta no cambia.
- **Otro borrador para editar (`needEditDraftProvider`):** si alguien deja a medias "Publicar lo que necesito" y edita otra solicitud, su borrador no se pierde.
- **La fecha guardada vuelve a su opción rápida** ("Esta semana" o "Vie 13 nov") si coincide; si no, queda en "Elegir fecha". Sin esto salían dos chips con la misma fecha.
- **`myWanted` y las rutas de editar piden sesión** (`requiresSession`).

**Errores a evitar**
- **Después de cerrar el flujo, la pantalla ya no existe:** `saveNeedEdit` usa `ProviderScope.containerOf` (tomado antes de volver) para recargar la lista y limpiar el borrador.
- **El monto de la tarjeta es un `Text.rich`** ("Hasta $700"): en las pruebas se busca con `findRichText: true`.
- **La hoja siguiente abre 240 ms después:** las pruebas esperan 300 ms antes de buscarla (`pumpAndSettle` no espera un `Future.delayed` sin cuadros).

**Pendientes con dueño**
- `NOTE (HU-25)`: proponer cerrar la solicitud al completarse su pedido (RN-15), en la API.
- `NOTE (HU-30)`: avisar a quienes ofrecieron.

## T31 — Ver y elegir ofertas (09-Nov-2026, SCRUM-39, HU-17)

**Qué se hizo**
- "Compara las ofertas" en `Mis-solicitudes` (`ReceivedOffersSection`):
  - quien ofrece con ★, número de calificaciones y carrera;
  - "Mejor reputación", "Menor precio" o "Aceptada";
  - el precio frente al presupuesto, el mensaje y el estado.
- "Ordenar ofertas": Recomendadas, Menor precio y Mejor reputación.
- "Rechazar" con diálogo y "Deshacer" (la API se llama al terminar el aviso de 4 s).
- "Aceptar" con diálogo: abre el chat con el saludo escrito. "Abrir chat" no decide.
- El chat reconoce una oferta: "OFERTA DE VALERIA · SE BUSCA" o "TU OFERTA · SE BUSCA", sin "Ver". `ChatScreen.draft` llega por el `extra` de `/chat/:id`.
- La hoja de HU-16 no deja cambiar una oferta ya elegida o rechazada.
- API `0.5.0-alpha.11`. Tests 418 · analyze 0 · critic PASS. Captura `mis-solicitudes-ofertas`: tarjeta de 217 pt igual que la maqueta.

**Decisiones (con su porqué)**
- **"Deshacer" en la app, sin endpoint:** la API rechaza de forma definitiva; esperar al aviso evita un endpoint para revertir.
- **El saludo se deja escrito, no se envía:** la persona decide si lo manda o lo cambia.
- **Masculino genérico en el estado ("Usado · como nuevo"):** la maqueta usa el femenino porque habla de una calculadora.

**Errores a evitar**
- **Después de un `push`, `routeInformationProvider` no cambia en las pruebas:** para saber qué chat se abrió, busca el `ChatScreen` y su `target`.
- **Un temporizador pendiente al terminar un widget test es error:** avanza el reloj más allá de `ReceivedOffersSection.undoWindow` antes de terminar.
- **`ref` no se usa en `dispose`:** el repositorio se guarda antes (`late final _repository`) para enviar los rechazos pendientes al salir.

## T30 — "Yo tengo este producto" (09-Nov-2026, SCRUM-38, HU-16)

**Qué se hizo**
- El boleto de `Se-busca` abre la hoja "Yo tengo este producto" (`Yo-tengo-vincular` y `Yo-tengo-oferta`):
  - vincular una de mis publicaciones disponibles con un mensaje opcional;
  - u ofrecer sin publicar: descripción, precio, Nuevo/Usado y foto opcional;
  - aviso "dentro" o "arriba" de su presupuesto.
- Sin publicaciones solo hay oferta directa. Si ya ofrecí, abre con mi oferta y "Actualizar oferta" (RN-14).
- `Yo-tengo-enviada` con "Ir a mensajes" y "Seguir viendo solicitudes"; el tablero vuelve a pedirse y suma la oferta.
- `myOffer`/`sendOffer` sobre `GET`/`PUT /wanted/{id}/offers/mine` (API `0.5.0-alpha.10`).
- `CssDashedBorderPainter` pasó a `core/widgets/css_dashes.dart`.
- Tests 405 · analyze 0 · critic PASS. Capturas contra la maqueta: hoja a 90 pt y título a 130 pt; "¡Oferta enviada!" a 383 pt (maqueta 382).
- Fix aparte (#40): el CI de `main` falló en `analyze` tras HU-15 por dos listas sin tipo en `tool/screenshots_test.dart`.

**Decisiones (con su porqué)**
- **Una hoja con pestañas:** la maqueta cambia de pantalla sin cerrar la hoja; en la app es un selector.
- **La foto se conserva al editar:** la app guarda la llave que trae la respuesta (`/media/...` sin la diagonal).
- **"Ir a mensajes" solo abre la bandeja:** la conversación de una oferta la abre quien busca (HU-17); las notas viejas de HU-16 sobre "Compara las ofertas" y la bandeja pasaron a HU-17.

**Errores a evitar**
- **Corre `flutter analyze` después del último cambio, también en `tool/`:** las escenas nuevas de HU-15 se agregaron después del último análisis y rompieron el CI de `main`.
- **`(a, b).wait` lanza `ParallelWaitError`, que es un `Error`:** para dos cargas a la vez usa `Future.wait<Object?>` y atrapa `ApiFailure`.
- **Los constructores con nombre se escriben `const new listing(...)`:** `new.listing` no compila en Dart 3.13.

## T29 — Tablero "Se busca" (09-Nov-2026, SCRUM-37, HU-15)

**Qué se hizo**
- La pestaña "Se busca" deja de ser un aviso: con sesión `Se-busca` (lupa, "Filtrar solicitudes" con Categoría, Presupuesto y Fecha límite, y el número de filtros) y sin sesión `Se-busca-visitante` (encabezado rojo, tres pasos, "Lo que se busca hoy" y "¿Necesitas algo?"). Con eso queda el "Se busca" que le faltaba a HU-48.
- `GET /api/v1/wanted` (API `0.5.0-alpha.9`) con páginas al llegar al final; la fila "Se busca" de Inicio sale del mismo tablero.
- Piezas nuevas de 02-04: `MusubiMultiOptions` (marca cuadrada y "Ver solicitudes"), `CampusChip(onBrand:)`, íconos `handshake` y `arrowDownUp` y el token `brandDeep`.
- Tests 396 · analyze 0 · critic PASS. Capturas contra la maqueta: título a 77 pt, primer boleto a 114 pt (maqueta 115) y "Lo que se busca hoy" a 333 pt en las dos.
- `pubspec.yaml` sigue en `0.5.1+7`: va en el lote de Google Play (HU-09, HU-10, HU-13, HU-15, HU-28 y HU-57).

**Decisiones (con su porqué)**
- **Nombre completo y carrera solo con sesión:** así lo muestran `Se-busca` y `Se-busca-visitante`; el visitante recibe el nombre corto (RNF-05).
- **"Otro" al final de Categoría:** una solicitud puede ser de "Otro" (HU-13) aunque la maqueta no lo liste.
- **"Se busca" de Inicio es secundaria:** si el tablero falla, Inicio sale sin ella en vez de mostrar el error completo.
- **"Yo tengo este producto" con sesión avisa "Muy pronto…":** la oferta es HU-16 (`NOTE (HU-16)`), que sigue en el Sprint 4.

**Errores a evitar**
- **La letra de prueba es más ancha:** un `Row` con título, chip y botones se desborda en los widget tests; el título va en `Flexible` + `FittedBox`.
- **Las hojas eligen 160 ms después y la siguiente abre 240 ms después:** en los tests, tras tocar una opción hay que avanzar el reloj antes de `pumpAndSettle`.
- **`(a, b).wait` envuelve el error en `ParallelWaitError`:** Inicio dejó de recibir `ApiFailure`; se volvió a `Future.wait` con el tablero aparte.

## T28 — Publicar lo que necesito y Mis solicitudes (09-Nov-2026, SCRUM-35, HU-13)

**Qué se hizo**
- `lib/features/purchase_requests/` (M-05):
  - `Necesidad-1`…`Necesidad-3` con un borrador en memoria (`needDraftProvider`);
  - `Necesidad-publicada` con las coincidencias de la búsqueda (HU-09), primero las que caben en el presupuesto;
  - `Mis-solicitudes` (Activas/Cerradas y "Cambiar").
- Perfil: renglón "Mis solicitudes" ("N activas · N ofertas") y Privacidad en un renglón aparte.
- `SellStepLayout` con `steps`, `heading`, `onSave` y `top`; ícono `target`; `longDate`.
- 5 escenas en `tool/screenshots_test.dart`, comparadas con la maqueta. 352 pruebas, analyze 0, critic PASS.

**Decisiones (con su porqué)**
- **La carpeta es `purchase_requests` y las clases `Wanted*`:** `docs/modulos.md` fija la carpeta de M-05; las clases se llaman como en la API.
- **"Elegir fecha" abre las fechas de la maqueta (`NEED_DATES`):** lunes, miércoles y viernes de la semana que entra y el lunes siguiente. El calendario de Material no es parte del sistema visual.
- **Mis solicitudes está en la rama de Perfil:** la maqueta la muestra con la barra de pestañas. Desde "Ver mi solicitud" no hay nada atrás, así que "Regresar" lleva a Perfil.
- **La cantidad siempre se ve (pedido del usuario):** en la vista previa y el boleto publicado ("vie 9 oct · 2 piezas") y, si es más de una, en Mis solicitudes y en "Cambiar". El script de la maqueta la quitaba al redibujar.
- **"Compara las ofertas" queda vacío hasta HU-16/HU-17**, aunque la tarjeta diga "3 ofertas" con datos de muestra.

**Errores a evitar**
- **`Center` dentro de un `Wrap` ocupa todo el ancho:** los chips salían apilados y centrados. Usa `Center(widthFactor: 1)`.
- **Un `<legend>` de `<fieldset>` no respeta el `padding-top`:** el navegador lo pega al bloque de arriba y deja el relleno debajo. Mide la captura, no el CSS.
- **Con la fuente Ahem de las pruebas, una fila con textos largos se desborda:** usa `Flexible`/`FittedBox` donde la maqueta corta con `ellipsis`.
- **`context.pop()` falla si la pantalla se abrió con `go`:** revisa `canPop()`.

## T27 — Filtrar productos por categoría, precio y estado (08-Nov-2026, SCRUM-27, HU-10)

> Las revisiones del 08-Nov corrigieron el alcance inicial: donde esta entrada diga
> «máximo 3», «sin agregados» o «sin Más relevantes», manda lo que está al final.

**Qué se hizo**
- Botón de filtros (`slidersHorizontal`) a la derecha del campo de `Busqueda`, con globo del número de filtros activos (máximo 3).
- Hoja `Busqueda-filtros` (`search_filter_sheet.dart`): chips de categoría desde `GET /api/v1/categories`, mínimo y máximo en pesos con `$`, histograma decorativo, segmentado `Todos`/`Nuevo`/`Usado`, `Limpiar` y `Ver N resultados` (vista previa con 300 ms de retardo).
- `SearchFilter` y `ProductConditionFilter` en `domain/search_filter.dart`, separados de `CatalogFilter` de Inicio.
- `CatalogRepository.search` acepta `filter`; `categories()` nuevo en la interfaz, HTTP y demo. El HTTP manda `category`, `minPriceCents`, `maxPriceCents` y `condition` solo cuando existen.
- `SearchState.filter`, `applyFilter` y `searchPreviewProvider`; `categoriesProvider` en `home_providers.dart`; `prefixText` en `MusubiTextField`.
- Pruebas: data HTTP (parámetros, `400` de rango), demo (filtros locales), providers (`applyFilter`, `loadMore`, `clear`), pantalla y hoja. Total 340.

**Decisiones (con su porqué)**
- **`SearchFilter` separado de `CatalogFilter`:** Inicio conserva categoría + "Ocultar agotados"; un solo modelo obligaba a que la búsqueda mostrara un interruptor sin efecto.
- **Precio en pesos en la UI y centavos en el contrato:** sin decimales flotantes y alineado con `priceCents`; los límites son inclusivos y vacío es sin límite.
- **La API filtra; la app no:** coincidencias, `total` y cursor salen del back; la vista previa del CTA usa la misma consulta, así el número no miente.
- **Sin "Ocultar agotados" en la búsqueda:** con `q` la API nunca devuelve agotados (HU-09); el interruptor sería un no-op.
- **Sin "Más relevantes":** Jira no lo pide y la API ordena por fecha (`NOTE (HU-10)`).
- **Los filtros viven en el estado de la búsqueda:** se descartan al salir con el `autoDispose`; la X del campo borra el texto pero conserva los filtros, y `Limpiar` es la acción explícita.
- **Validación local antes de llamar:** mínimo mayor que máximo no aplica ni consulta; la API vuelve a validar (`listings.invalid_price_range`).
- **Cambiar categoría o estado cancela el retardo del precio:** si no, el temporizador pisaba la selección con el borrador anterior (lo detectó la prueba de pantalla).

**Errores a evitar**
- **El borrador del precio se pisaba:** `Timer` + `setState` guardaba el `SearchFilter` completo; hay que mezclar solo `minCents`/`maxCents` sobre `_draft` y cancelar el temporizador al tocar otra opción.
- **`categoriesProvider` necesita tipo explícito:** el analizador pide la anotación (`FutureProvider<List<CatalogCategory>>`) por la regla `specify_nonobvious_property_types`.
- **El filtro puede llegar después de las teclas:** al escribir precio y tocar `Usado` antes del retardo, el selector debe leer `_cents(_min)`/`_cents(_max)`, no el `_draft` viejo.
### Revisión 1 — hoja de filtros en el teléfono (08-Nov-2026)

- **Chips en fila:** `Container(alignment: center)` dentro de un `Wrap` se estiraba al ancho; se cambió por `Padding(vertical: 3)` + chip de 38 (toque de 44).
- **Slider y `Ocultar agotados`:** la maqueta los trae; se agregaron `RangeSlider` de dos pulgares e interruptor. Apagado manda `hideSoldOut=false`.
- **Filtrar sin texto:** `applyFilter` ahora consulta el catálogo filtrado.
- **`clear()`:** con filtros vuelve a mostrar el catálogo filtrado, no la invitación.

### Revisión 2 — orden, cabecera, historial e Inicio (08-Nov-2026)

- **Slider 0–$2,000+** (sin límite superior) e histograma que recolorea con el rango.
- **Orden:** dropdown `Ordenar por` y `sort` en la API; `relevance` ordena como `newest` (`NOTE (HU-09)`).
- **Cabecera:** `N resultados en` + píldora `UTTT` y el orden a la derecha.
- **Historial:** hasta 5, en memoria de la sesión (RNF-07), con `Limpiar`.
- **Inicio delega:** su botón `Filtrar` abre `/buscar?filtros=1`; se retiraron `filter_sheet.dart`, `CatalogFilter` y su proveedor.
- **Toast:** `Filtros borrados` como aviso flotante en el `Overlay` raíz (el `SnackBar` queda debajo de la hoja modal).

### Revisión 3 — lista completa y paginación (08-Nov-2026)

- **Al entrar se listan todas las publicaciones**; se retiró la invitación y `hasCriteria`.
- **Paginación por `page`** (20 por página) con flechas y números; `Cargar más`, `nextCursor`, `loadingMore` y `hasMore` salieron del estado.

### Revisión 5 — hoja "Filtrar" de Inicio restaurada (08-Nov-2026)

- **El revisor la señaló:** el lineamiento 4 no permite quitar funciones de la maqueta, y la escena `filtro` de `tool/screenshots_test.dart` seguía esperando la hoja de Inicio.
- **Se restauró `filter_sheet.dart`, `CatalogFilter`, `catalogFilterProvider`, `filterPreviewProvider`, el globo del conteo, el título por categoría y el filtro del feed.** La búsqueda conserva su hoja con precio, estado y orden; el parámetro `?filtros=1` se retiró por no tener llamador.
- Escena `filtro` verificada con `SHOTS` y `ONLY=filtro`: abre la hoja de Inicio.
- Pruebas: 369.

### Revisión 4 — categorías múltiples y cierre documental (08-Nov-2026)

- **Categorías múltiples:** `SearchFilter.categories` es una lista; se envían repitiendo `category=slug` (`?category=libros&category=dibujo`).
- **Auditoría de trazabilidad:** specs de HU-09 y 02-04 reconciliadas, `NOTE` obsoletos fuera y pruebas nuevas del histograma, reingreso sin filtros y término del historial.
- **Contrato final contra la API del PR #53:** `sort=relevance|newest|priceAsc|priceDesc`, `category` repetido, `page` y `hideSoldOut` opcional.

## T26 — Reportar y bloquear + foto en el chat (08-Nov-2026, SCRUM-57 y SCRUM-95, HU-28 y HU-57)

**Qué se hizo**
- `lib/features/reputation/` (M-13): reportar (`showReportSheet`: motivos de la maqueta y "Cuéntanos qué pasó") y "Usuarios bloqueados" (`showBlockedUsersSheet`).
- Chat:
  - "Más opciones" con las cuatro opciones de `chatMoreSheet`;
  - "Bloquear a …" con el diálogo de la maqueta;
  - aviso "No puedes responder a esta conversación." en lugar de la caja si `canReply` es `false` o un envío responde `chat.blocked`.
- Ajustes → "Reportar un problema". Privacidad → "Usuarios bloqueados" (número o "Ninguno").
- La foto de perfil de la otra persona en el encabezado del chat y en la bandeja (`ProfileAvatar` con `palette`). Antes solo iniciales; lo pidió el usuario.
- `MusubiTextField(multiline: true)` (`.s-field textarea`) e íconos `flag` y `circleHelp`.
- 5 escenas nuevas en `tool/screenshots_test.dart`, comparadas con capturas de la maqueta.
- 340 pruebas, analyze 0, critic PASS.

**Decisiones (con su porqué)**
- **El texto bajo "Cuéntanos qué pasó" cambia:** la maqueta remite a un "chat de soporte" que no existe; el equipo responde por correo.
- **"Ver perfil" y "Silenciar" se muestran con "llega muy pronto":** están en la maqueta (lineamiento 4) y dependen de HU-05 y HU-31.
- **El aviso no dice quién bloqueó:** la API solo manda `canReply`.

**Errores a evitar**
- **`pumpAndSettle` no espera un `Future.delayed` sin cuadros pendientes:** después de elegir una opción (160 ms) y antes de la siguiente hoja (240 ms) hay que hacer `pump(Duration)` (helper `pick`).
- **Una fila nueva en Ajustes deja "Cerrar sesión" fuera de la pantalla de prueba:** la lista es perezosa y no lo construye. `tapText` ahora hace `scrollUntilVisible`.
- **Las funciones de la maqueta están dentro de un cierre:** para capturar una hoja con Edge sin interfaz hay que simular toques (`button.click()`), no llamar `chatMoreSheet()`.

## T25 — Buscar productos por palabra clave (07-Nov-2026, SCRUM-26, HU-09)

**Qué se hizo**
- `/buscar` es `SearchScreen` (`Busqueda` y `Busqueda-vacia` de la maqueta):
  - campo compacto con búsqueda al escribir (300 ms de retardo) y al enviar, y borrar;
  - contador, mosaico de dos columnas con `RecentTile` (título en dos líneas) y apertura del detalle;
  - estados inicial, cargando, vacío y error con "Reintentar";
  - "Cargar más" con el cursor de la API.
- `ProductPage` y `CatalogRepository.search`; implementación HTTP sobre la fila 73 (`GET /api/v1/products?q=`) y búsqueda local en `DemoCatalogRepository`.
- `SearchController` (`AsyncNotifier`) con primera página, paginación y descarte de respuestas atrasadas; el fake del repositorio registra `query` y `cursor`.
- Pruebas: data HTTP, demo, providers, pantalla y navegación. Total 325.

**Decisiones (con su porqué)**
- **Buscar mientras se escribe con 300 ms de retardo:** evita una petición por carácter y aprovecha la coincidencia por prefijo de la API (`calc` encuentra `Calculadora`). Enviar consulta de inmediato.
- **Solo la última búsqueda puede cambiar el estado:** escribir rápido puede dejar respuestas en vuelo; un número de petición descarta las viejas y las tarjetas anteriores se conservan sin parpadeo.
- **`/buscar` se limpia al salir:** el provider es `autoDispose`; al volver a abrir no se ven resultados viejos ni queda el término en memoria.
- **`ProductPage` vive en `home_feed.dart`:** la vitrina y la búsqueda comparten la misma forma; no se crea un archivo para una clase de tres campos.
- **`loadMore` conserva las tarjetas si falla:** la persona no pierde lo que ya ve; el error se avisa con un snack.
- **Sin filtros ni historial de búsquedas:** los filtros son HU-10 (`NOTE (HU-10)`); no se guarda el historial porque RNF-07 prohíbe persistir `q`. El guardado local de productos quedó fuera del MVP (HU-53 decidió sin conexión el 08-Nov-2026).
- **El estado vacío no guarda la búsqueda ni avisa:** esas acciones son HU-12 (`NOTE (HU-12)`).
- **Los agotados no se filtran en la app:** con `q` la API nunca los devuelve.

**Errores a evitar**
- **No repitas el mismo texto en el campo y en el estado inicial:** `find.text('Busca en tu campus')` encontró dos widgets. El título del estado es "Busca lo que necesitas".
- **`MusubiIcon` ya mide 24 por defecto:** no pases `size: 24`; el analizador lo marca como redundante.
- **La búsqueda de muestra coincide por prefijo y solo quita el plural:** quitar también la vocal final ya no representa a la API (`calc` y `calculadora` deben coincidir con `Calculadora`).
- **Las pruebas de la búsqueda en vivo necesitan avanzar el reloj del `Timer`:** `pump(300 ms)`; sin eso la consulta no sale y la prueba falla por una razón falsa.
- **Riverpod 3 ya no tiene la clase `AutoDisposeAsyncNotifierProvider`:** `autoDispose` es el parámetro `isAutoDispose: true` del provider.

## T24 — Detalle del producto y contexto del chat (06-Nov-2026, SCRUM-28 y SCRUM-30, HU-11 y HU-21)

**Qué se hizo**
- `ProductScreen` (`Producto` / `Producto-visitante`) en `/producto/:id`:
  - Inicio lo abre, también para visitantes;
  - "Mensaje" y "Comprar" llevan al chat;
  - "Ver" del chat lo abre (HU-21).
- `ProfileRepository.publicProfile` para la tarjeta de quien vende. La pantalla `Perfil-vendedor` es de HU-05.
- App `0.5.1+7`. Pruebas: 292.

**Decisiones (con su porqué)**
- **El visitante no ve quién vende:** la maqueta lo muestra, pero la API lo oculta sin sesión (RNF-05, la misma regla de la vitrina). La tarjeta invita a crear la cuenta.

**Errores a evitar**
- **La letra de las pruebas es más ancha que Plus Jakarta Sans:** un texto fijo en una `Row` que en el teléfono cabe, en la prueba desborda. Los textos de botones y filas van en `Flexible` con `ellipsis`; además protege a quien usa letra grande. Pasó con "Al entrar, vuelves justo aquí." de la hoja "Crea tu cuenta".

## T23 — Chat en tiempo real y bandeja (06-Nov-2026, SCRUM-29 y SCRUM-31, HU-20 y HU-22)

**Qué se hizo**
- `lib/features/chat/`:
  - `Chat-Valeria` (`ChatScreen`) y `Mensajes` (`InboxScreen`);
  - repositorio HTTP;
  - `SignalRChatRealtime`, un cliente propio del protocolo JSON de SignalR sobre `dart:io` `WebSocket`.
- Con sesión, tocar un producto en Inicio abre el chat con quien lo vende (hasta que exista el detalle de HU-11).
- App `0.5.0+6`. Pruebas: 284.

**Decisiones (con su porqué)**
- **Sin paquete de SignalR:** la API solo usa WebSockets sin negociar y un evento. Un cliente de ~150 líneas, probado contra un hub real local, evita una dependencia (00-01).
- **La conexión se enciende al abrir `Mensajes` o un chat:** si se enciende al arrancar la app, todas las pruebas que montan `MusubiApp` necesitan configurar la red (89 fallaron así).
- **El token se renueva por el `AuthInterceptor`:** renovar en paralelo usa dos veces el refresh token y la API cierra la sesión (02-03).
- **"Mío" = `senderId` igual al `sub` del access token** (`SessionTokens.userId`): no hace falta pedir el perfil.

**Errores a evitar**
- **`router.push(...)` termina cuando la pantalla se cierra:** si una prueba lo espera con `await`, se cuelga para siempre. Usa `unawaited`.
- **Una animación con `Future.delayed` deja un timer pendiente** y la prueba falla al terminar: pon la espera dentro del `AnimationController` (el halo de "Resumir acuerdo").
- **"Todo miembro…" al inicio de un comentario rompe `flutter_style_todos`:** escribe "Cada miembro…".
- **La maqueta se captura con `#sesion.<Pantalla>`** (por ejemplo, `#sesion.Chat-Valeria`). Con `#<Pantalla>` abre la portada.

## T22 — Rechazos de la moderación en Vender (03-Nov-2026, SCRUM-92, musubi-api 02-07)

**Qué se hizo**
- `PhotoUpload.rejected`: una foto que la API no acepta (`moderation.image_*` o `listings.photo_*`) queda rechazada con el mensaje de la API.
  - No se reintenta sola.
  - Su miniatura muestra un aviso y, al tocarla, explica por qué.
  - Al publicar se pide quitarla.
- Los textos rechazados (`moderation.text_rejected`) ya llegaban con su mensaje a `Vender-4`.

**Errores a evitar**
- **No trates un 4xx de la API como falla de red:** antes, una foto rechazada se reintentaba y terminaba en "Revisa tu conexión".
## T21 — Caché de la app (03-Nov-2026, SCRUM-91, 02-06)

**Qué se hizo**
- `EtagCacheInterceptor` en `dioProvider`: manda el `If-None-Match` de la copia y, con un `304` de la API, entrega la copia como `200`. La llave es identidad + URL, con un tope de 64 copias.

**Decisiones (con su porqué)**
- **Sin paquete de caché HTTP:** un interceptor propio basta y queda dentro del stack.
- **La identidad va en la llave:** una cuenta nunca recibe la copia de otra.

**Errores a evitar**
- **Un `304` es error para Dio** (`validateStatus` 2xx): el interceptor lo acepta solo cuando manda un `If-None-Match`.

## T20 — HU-04 Editar mi perfil (03-Nov-2026, SCRUM-22)

**Qué se hizo**
- `lib/features/profile/`: dominio (`MyProfile`, `Career`, `AcademicTerm`, `ProfileVisibility`), `HttpProfileRepository` y `myProfileProvider`. Un mismo estado alimenta `Perfil`, `Ajustes` y `Privacidad`.
- Pantallas iguales a la maqueta, en claro y oscuro:
  - `Perfil`: estadísticas y mosaicos "Mis publicaciones" y "Privacidad";
  - `Ajustes` (ahora en `settings_screen.dart`), con la versión al pie;
  - hojas "Datos personales" (foto, carrera y cuatrimestre), "Correo institucional" y "Cambiar contraseña";
  - "Quién te ve" en `Privacidad`.
- Piezas nuevas en `core/widgets`: `MusubiPanel`/`showMusubiPanel` (`UI.sheet`), `MusubiOptions` (`UI.options`), `PanelCard`/`PanelNote`, `ProfileAvatar` y el ícono `bellOff`. También el token `chevron` (`#9A9AA0`), `MusubiTextField(sheet: true)` (`.s-field`) y `MusubiSwitch.knobColor`.
- Cambiar la contraseña: `AccountRepository.changePassword` y `SessionController.signIn` con la sesión nueva.
- Versión `0.4.0+5` (`app_version.dart`, verificada contra `pubspec.yaml`). Pruebas: 224 → 253.

**Decisiones (con su porqué)**
- **Lo que no existe no se muestra:** "Mis apartados", "Mis solicitudes", "Favoritos", "Mis pedidos", "Cuenta para recibir pagos", modo noche, avisos, "Centro de ayuda", "Reportar", "Usuarios bloqueados" y "Descargar mis datos". Cada uno queda con su `NOTE (HU-NN)`.
- **El campo de carrera muestra el nombre corto** ("Ing. en Sistemas", como la maqueta); la lista muestra el oficial.
- **"Mostrar si estoy en línea" apagado por defecto:** así lo trae la maqueta (`sw('enLinea', false)`). La API se alineó en el PR #29.
- **Interruptores optimistas:** cambian al instante; si la API falla, regresan y lo explican.
- **La hoja con título mide lo que su contenido** (`.sheet-tall` solo fija el mínimo del 62 %) y las acciones quedan abajo.

**Errores a evitar**
- **`ensureVisible` + `tap` sin `pump()`:** el toque usa la posición anterior al desplazamiento. Corregido en el arnés de `session_flow_test.dart`.
- **Dentro de una hoja (`.sheet-b`), la maqueta hereda `line-height: 22px`:** etiquetas y ayudas son más altas que en las pantallas (`MusubiTextField(sheet: true)`).
- **`#FFFFFF` en la maqueta oscura se vuelve el fondo:** el cuadro del escudo y la perilla de `Privacidad` son oscuros; `#FEFEFE` (`Ajustes`) y el `fill` dentro de un SVG (anillo de la insignia) siguen blancos.
- **Margen negativo (`.opts{margin:0 -10px}`):** Flutter no lo acepta en `Container`. Se resuelve con un relleno menor en la hoja (`bodyInset: 12`).
- **Respaldo para una prueba de mordida:** `git checkout` no restaura un archivo nuevo. Respalda antes de editar.

## T19 — Publicar en Google Play desde GitHub Actions (02-Nov-2026, SCRUM-89)

**Qué se hizo**
- `.github/workflows/release-play.yml`:
  - se lanza a mano y solo desde `main`, en el entorno `google-play`;
  - pasos: pruebas → AAB firmado → `r0adkll/upload-google-play` v1.1.5 (fijado por SHA) → etiqueta `app-vX.Y.Z+N`.
- Notas de la versión en `docs/play/whatsnew/whatsnew-es-419`. La guía de configuración está en `docs/play/README.md`.

**Decisiones (con su porqué)**
- **`r0adkll/upload-google-play`:** MIT, la más usada, mantenida y sin dependencias que instalar. Hacerlo a mano con la API (`edits`) es más código, sin beneficio.
- **Entorno `google-play` con solo `main` permitido:** la llave de subida y la cuenta de servicio no quedan al alcance de una rama cualquiera.
- **La etiqueta ya existente frena la publicación:** dos versiones no pueden tener el mismo versionCode.

**Primera corrida (03-Nov-2026):** `0.3.0+4` subió a la prueba cerrada (`alpha`). Run 41590675848.

**Errores a evitar**
- **"The caller does not have permission":** la cuenta de servicio necesita permisos de la app en Play Console, en Gestionar cuenta → Usuarios y permisos. Los roles de Google Cloud no bastan.
- **`git tag -a` en el runner:** sin `user.name`/`user.email` falla con exit 128 (la subida ya ocurrió). El workflow ahora configura `github-actions[bot]`; la etiqueta `app-v0.3.0+4` se creó a mano.
- **Aviso de la action:** `track` está obsoleto en favor de `tracks`. Sigue funcionando en v1.1.5; hay que migrarlo al subir de versión.

## T18 — HU-46 Eliminar mi cuenta desde la app (30-Oct-2026, SCRUM-32)

**Qué se hizo**
- `Ajustes` tiene la sección "Privacidad y seguridad", que lleva a `Privacidad` (`/ajustes/privacidad`), igual a la maqueta: resumen rojo, "TUS DATOS" y "Eliminar mi cuenta".
- El flujo: diálogo de la maqueta → hoja "Confirma tu contraseña" → la API borra la cuenta → Inicio como visitante y el aviso "Eliminamos tu cuenta y tus datos.".
- `AccountRepository`/`HttpAccountRepository` (con sesión). `SettingsRow` pasó a un archivo compartido. `MusubiTopBar.titleAtStart`, el token `dangerText` y el ícono `trash`.
- App `0.3.0+4`. Pruebas: 224/224. La captura `privacidad` coincide con la maqueta, salvo "Quién te ve" (HU-04).

**Decisiones (con su porqué)**
- **La contraseña va en una hoja, después del diálogo de la maqueta:** se conserva el diálogo y se agrega la seguridad (lineamiento 4).
- **Al terminar se llama a `signOut()` y no a `logOut()`:** la API ya borró las sesiones, así que no hay nada que revocar.

**Errores a evitar**
- **Con `context.push`,** `routerDelegate.currentConfiguration.uri` sigue reportando la ruta base. En las pruebas, verifica la pantalla con `find.byType`.

## T17 — Cuenta de revisión de Google Play (29-Oct-2026, SCRUM-88)

- La API acepta `@musubiapp.com.mx` en la UTTT (`musubi-api` `db/003`). Con `revision@musubiapp.com.mx` se llena "Acceso a la app" en Play Console (`docs/play/README.md`). La contraseña vive solo en el gestor del titular.
- Fila de versionado: API `0.3.0-alpha.3`, esquema 3 (sección compartida).

## T16 — Primera versión para Google Play (29-Oct-2026, SCRUM-87)

**Qué se hizo**
- Llave de subida (RSA 4096, alias `upload`) en la carpeta `.musubi-play` del perfil del titular, fuera del repo. `android/key.properties` (ignorado) apunta a ella.
- App `0.3.0+3`, con su fila en `docs/versionado.md` (sección compartida). AAB de release firmado contra `https://api.musubiapp.com.mx`.
- `docs/play/` con la ficha es-419, las respuestas de "Contenido de la app" y "Seguridad de los datos", el ícono de 512 px (PNG de 32 bits), el gráfico de 1024 × 500 y 6 capturas de 1170 × 2340.
- `tool/screenshots_test.dart` acepta `SHOT_HEIGHT`: con 780 da 2:1, el límite de Play.

**Decisiones (con su porqué)**
- **Sin captura de Inicio con "Populares":** la versión real oculta esa sección hasta HU-11, y la ficha no debe prometer lo que la app no hace.
- **Gráficos con los arcos alargados del ícono adaptable:** con los arcos de la maqueta quedaba una costura en el cruce de los anillos.

- **Prueba cerrada publicada el 30-Oct-2026** (cuenta personal: 12 testers × 14 días seguidos → producción desde el ~13-Nov).

**Errores a evitar**
- **"Something went wrong on our end" al instalar desde Play:** había una Musubi instalada por cable, firmada con la llave de debug. Android no reemplaza una app firmada con otra llave: hay que desinstalarla primero.
- **Edge sin ventana genera PNG RGB de 24 bits**, y Play pide el ícono de 32 bits: hay que convertirlo (se hizo con Python puro, sin PIL).
- **Proporción de las capturas:** Play Console pide **9:16** exacto. Usa `SHOT_WIDTH=360 SHOT_HEIGHT=640` (1080 × 1920); las de 1170 × 2340 (2:1) no sirven.

## T15 — Specs en borrador de todo el backlog (29-Oct-2026, SCRUM-86)

**Qué se hizo**
- 47 HU pendientes con spec ligera (🚧 Borrador) en los dos repos: 94 carpetas en `specs/mNN-*/HU-NN-*/` con `spec.md`, `plan.md` y `task.md`.
- Las generó un script con datos de cuatro fuentes:
  - Jira: historia, criterios, RF/RNF y decisiones pendientes;
  - la maqueta: las pantallas de cada HU;
  - `docs/modelo-datos.md`: las colecciones;
  - `docs/modulos.md`: la carpeta de cada módulo.
- Specs técnicas en borrador:
  - musubi-api: 02-02 caché y `outbox`, 02-04 rendimiento HTTP, 02-06 observabilidad y 02-07 moderación;
  - musubi-app: 02-02 Google Play.
- `docs/trazabilidad.md` en "Spec en borrador", y la regla de `specs/README.md` (sección compartida) actualizada.

**Decisiones (con su porqué)**
- **Spec ligera para todo y detalle al iniciar cada HU:** el docente pide las specs desde el inicio. Detallar diseño y contratos semanas antes los desactualiza; así lo hacen Spec Kit y Kiro (constitución al inicio, specs por funcionalidad).
- **HU-43 sin spec** (fuera de alcance, D-01). **HU-42** con spec, marcada como posterior al MVP. **HU-48** en la API se cubre con HU-06 (vitrina pública).

**Errores a evitar**
- Una spec ligera **no** es una spec aprobada. Antes de programar una HU, completa su `plan.md` y resuelve las decisiones pendientes de su sección Límites.

## T12 — HU-04 Editar mi perfil: spec (27-Oct-2026, SCRUM-22)

**Qué se hizo**
- Se concilió Jira con la maqueta: `Perfil`, `Ajustes` con sus hojas "Datos personales", "Correo institucional" y "Cambiar contraseña", y `Privacidad` ("Quién te ve").

**Decisiones (con su porqué)**
- **El usuario pidió el módulo de perfil completo más una foto.** La foto se sube al elegirla, con el `PhotoPicker` de HU-06.
- **Carrera y cuatrimestre con selectores**, no con texto libre (usuario): datos uniformes y un periodo siempre válido para la carrera.
- **Lo que depende de otra HU se oculta**, no se pinta deshabilitado: mosaicos, filas de `Ajustes` y de `Privacidad` (cada uno con su `NOTE`).
- **Versión al pie de `Ajustes`** desde una constante verificada contra `pubspec.yaml`, sin `package_info_plus`.

## T14 — Dominio propio: aviso de privacidad y configuración de la nube (29-Oct-2026, SCRUM-84/85)

**Qué se hizo**
- **Aviso de privacidad:** el contacto es `contacto@musubiapp.com.mx` (antes decía "por definir"), y se agregó el enlace a https://musubiapp.com.mx/eliminar-cuenta. El sitio `musubi-landing` lo genera desde este archivo.
- **`config/prod.example.json`** apunta a `https://api.musubiapp.com.mx`, una URL fija y pública. Para compilar contra la nube basta copiarlo a `prod.json`.

**Decisiones (con su porqué)**
- **Sin domicilio físico en el aviso, solo el correo** (decisión del usuario). Las solicitudes ARCO se atienden por correo.
- **La URL real va en el ejemplo versionado:** ya no cambia al recrear la infraestructura y es pública, porque viaja dentro del APK. Así un compañero que clona el repo ya no ve "sin conexión".
## T13 — Guía del equipo y agentes de OpenCode (27-Oct-2026, SCRUM-83)

**Qué se hizo**
- `docs/guia-equipo.md`, idéntica en los dos repos (sección compartida): accesos, herramientas, cómo lee el proyecto cada herramienta, el flujo de una HU en 9 pasos, prompts para copiar, recursos que chocan entre personas, cómo probar en el celular y reglas del CI.
- `.opencode/agents/` con `security-reviewer`, `traceability-clerk` y `slice-scaffolder`. Remiten a `.claude/agents/`, que sigue siendo la fuente única.

**Decisiones (con su porqué)**
- **Mismas reglas para Claude Code y OpenCode:** OpenCode lee `AGENTS.md` y las skills de `.claude/skills/` (verificado en su documentación), pero no `.claude/agents/`. Por eso los agentes tienen una versión corta en `.opencode/agents/`.
- **La solo lectura en OpenCode se impone por `permission`:** `edit: deny` y bash solo para `git diff`, `git log` y `git show`, con la última regla que coincide ganando. Los hooks de Claude Code no corren en OpenCode.
- **Una sesión de IA por repo:** abierta en la carpeta `musubi/`, ninguna de las dos herramientas carga el `AGENTS.md` de los repos.

**Errores a evitar**
- **Números compartidos entre ramas:** `db/NNN`, `ExpectedVersion`, versiones, "T" de esta memoria y totales de `endpoints.md`. Quien fusiona segundo rebasa y renumera (guía §5).

## T11 — HU-06 Publicar un producto (27-Oct-2026, SCRUM-23)

**Qué se hizo**
- `features/listings`: `HttpListingsRepository`, `PhotoPicker` (`image_picker`), `SellDraftNotifier` (sube cada foto al agregarla), pantallas `sell_*`, `PublishOverlay` y `MyProductsScreen`.
- `HttpCatalogRepository` reemplaza a `PendingCatalogRepository`; las fotos se arman con `API_BASE_URL` porque CloudFront sirve `/media/*` en el mismo dominio.
- Íconos nuevos de la maqueta con el generador de 02-04. `PopIn` pasó a `core/widgets` con escala y curva configurables.
- Pruebas: 195 → 217 (flujo de venta, repositorios HTTP, borrador e Inicio sin "Populares").

**Decisiones (con su porqué)**
- **`image_picker` como excepción al stack** (aprobada por el usuario): es de flutter.dev, no agrega permisos y reduce la foto antes de subirla.
- **"Publicar" es una capa en el marco de pestañas:** en la maqueta la barra sigue encima y su botón cambia a "Cerrar".
- **"Populares" oculto sin vistas** (HU-11/49), por decisión del usuario.

**Errores a evitar**
- **`Image.file` en pruebas:** la lectura del archivo empieza dentro del reloj falso y nunca termina, así que `precacheImage` en `runAsync` se cuelga. Precargar las fotos antes de que la pantalla las pida.
- **Adaptador falso de Dio:** debe consumir `requestStream`. Si no, el archivo de un multipart queda abierto y Windows no deja borrarlo.
- **`CustomPaint(painter:)` se pinta debajo del hijo:** un borde punteado sobre un fondo va en `foregroundPainter`.
- **Flex en CSS:** un `width: 32px` dentro de un flex se encoge (`flex-shrink`). Medir en el DOM antes de copiar el número.
- **Chrome parte las palabras después del guion** ("fx-/991ES") y Flutter no: diferencia aceptada en las tarjetas.

## T10 — 02-04 Fidelidad con la maqueta (26/27-Oct-2026, SCRUM-82)

**Qué se hizo**
- **Componentes** de la maqueta en `lib/core/widgets/`, sin onda al tocar (`Pressable`): botón, campo, código de 6, casilla, switch, hojas, diálogo, aviso breve, esqueleto, barra superior y avatares.
- **Íconos Lucide** pintados desde el `d` de los SVG de la maqueta (`svg_path.dart`, `musubi_icons.dart`); licencia ISC en la pantalla de licencias.
- **Pantallas:**
  - cuenta: iniciar sesión, registro, verificación, bienvenida, recuperar contraseña, aviso y términos;
  - Inicio visitante y con sesión, con carga, error y "Filtrar";
  - hoja "Crea tu cuenta" con 9 ilustraciones;
  - Perfil, y Ajustes con "¿Cerrar sesión?".
- **Sesión y demo:**
  - `SessionProfile` en la sesión ("Hola, Ana");
  - "Abrir mi correo" por el canal `musubi/email`;
  - `DEMO_CATALOG` (solo dev) con los productos de la maqueta.
- **Herramienta:** `tool/screenshots_test.dart` captura a 390×844 @3x y con `RECTS=true` imprime las cajas de texto. La maqueta se midió con Edge sin ventana (capturas y `getBoundingClientRect` vía `--dump-dom`).
- **Pruebas:** 144 → 195.

**Decisiones (con su porqué)**
- **Íconos propios desde el SVG, sin paquete:** un paquete de íconos está fuera del stack (00-01) y no garantiza el mismo trazo.
- **Botones siempre habilitados que explican qué falta**, como la maqueta. En `Registro-error`, "Crear cuenta" se ve gris (`dimmed`) pero responde, como su `aria-disabled`: sacude el aviso y vuelve al correo.
- **Vitrina de muestra solo en dev:** `AppConfig.parse` la rechaza fuera de dev, para que un APK de producción nunca muestre datos inventados.
- **Animaciones sin fin de la maqueta con vueltas contadas** (onda de la bienvenida, sobre que flota): una animación infinita no deja asentar la pantalla en las pruebas y gasta batería.
- **"Publicaciones recientes" de la más nueva a la más vieja** (`HomeFeed.newestFirst`), como en `Inicio`.

**Errores a evitar**
- **Material cambia el texto:** inyecta `letterSpacing: 0.25` y su propia altura de línea. Fija las dos en cada texto (`MusubiType.style`); sin eso, los textos quedaban 3.6 % más anchos.
- **Redondeo de línea:** Flutter (SkParagraph) redondea cada línea a un entero, y Chrome a 3x redondea por separado el ascenso y el descenso (a 13 px: 16 contra 16.333). En columnas (etiqueta → campo) usa `CssLineBox`; si no, se acumula ~0.33 pt por texto.
- **Punteado:** Chrome pinta `1.5px dashed` a 3x con guion de 8 y hueco de 4 px del dispositivo, y ajusta el hueco para terminar en guion (`cssDashSegments`). Con 4.5/4.5 el boleto se veía distinto.
- **Barra inferior:** la de la maqueta es `box-sizing: border-box`. El borde de 1 px va dentro y el contenido empieza debajo.
- **Fuente Ahem de las pruebas:** sus textos son más anchos. Usa `Flexible`/ellipsis y prueba con letra al 130 %.
- **`find.bySemanticsLabel`** no encuentra nada sin semántica activa: busca por llaves o tipos.
- **Capturas a media animación:** las de la maqueta pueden salir así (la ilustración de la hoja en oscuro, el sobre que flota). Antes de "corregir", revisa la animación.
- **Mide la maqueta en el DOM**, no a ojo: la deriva de 1.7 pt de `Registro` solo apareció al comparar posiciones exactas.

## T9 — HU-48 fase 1 y 02-03 Marca y arranque (25-Oct-2026, SCRUM-73/81)

**Qué se hizo**
- `lib/features/marketplace/`: Inicio igual a la maqueta (encabezado, Populares Hoy/Semana, Recién publicados, Se busca, banner) con sus estados de carga, error y vacío. `PendingCatalogRepository` hasta HU-06.
- Hoja "Crea tu cuenta" (9 motivos del `GATE` del prototipo), pestañas Mensajes/Perfil/Publicar con la hoja, chip del campus y regreso a donde estabas (`returnPathProvider` + `?desde=`).
- Logotipo (`MusubiRingsPainter`), ícono adaptable + monocromo + PNG de Android 7, splash nativo (Android 12+ y anteriores) y splash animado de ~1.5 s.
- Pruebas: `visitor_flow_test.dart` (14), `brand_splash_test.dart` (4), `musubi_logo_test.dart` (4) → 144/144.

**Decisiones (con su porqué)**
- **Splash animado aunque la maqueta dice "sin splash":** lo pidió el usuario (lineamiento 4: agregar sí, quitar no). Va sobre la app ya construida y respeta "reducir animaciones".
- **Registro e inicio de sesión con `go`:** con `push`, la guardia del router no regresaba a `?desde=` al entrar.
- **Sin el reintento automático de Riverpod 3 en Inicio:** el error se ve al instante y la maqueta trae "Reintentar".
- **Módulo `marketplace` y no `home`:** así lo fija `docs/modulos.md` (M-04).

**Self-tests**
- Pestañas sin la hoja → falla "el visitante que toca Perfil ve Crea tu perfil".
- La bienvenida sin el regreso → falla "Crear cuenta: tras la bienvenida vuelve a donde estaba".

**Errores a evitar**
- **Riverpod 3 reintenta solo** los proveedores que fallan (con espera creciente): un estado de error nunca se ve si no se pasa `retry: (_, _) => null`.
- `scrollUntilVisible` con listas horizontales dentro de una vertical: pasar `scrollable: find.byType(Scrollable).first`; `ensureVisible` mueve la horizontal.
- `headlineSmall` no está en el tema: cae en el estilo de Material (peso normal). Usar `titleLarge` y los estilos de `MusubiType`.
- En el logotipo, el arco de hueco y el de color no deben terminar juntos: el suavizado deja una costura clara.
- Las capturas de la maqueta en modo headless se hacen con Edge (`--headless=new --screenshot`) sobre una copia del HTML con `#flujo.Pantalla`; las hojas no abren con clics simulados.

## T8 — Prueba en un celular por USB (25-Oct-2026, SCRUM-79)

- La PC no tiene emulador (6 GB de RAM, sin hipervisor): se probó HU-01/02/03/47/56 en un Galaxy A54 por USB contra la API local.
- `adb reverse tcp:5080 tcp:5080` + `config/usb.example.json` (`http://localhost:5080`); `localhost` se agregó a la excepción de HTTP de debug/profile (release sigue solo HTTPS; `test/security/android_config_test.dart` lo verifica).
- **Error a evitar:** si el cable se mueve, el celular se desconecta y `adb reverse` se pierde; la app queda "sin conexión" hasta repetirlo.

## T7 — HU-02 + HU-56 Iniciar y cerrar sesión, recuperar la contraseña (21-Oct-2026, SCRUM-20/78)

**Qué se hizo**
- `core/session/session_api.dart`: `HttpSessionApi` (`refresh`, `revoke`) sobre `publicDioProvider`; `sessionRefresherProvider` ya renueva de verdad.
- `SessionController.logOut` (revoca y borra; sin red borra igual); `SessionTokens.fromApi` compartido.
- Pantallas `SignInScreen` (maqueta `Iniciar-sesion`/`-error`), `ForgotPasswordScreen` (dos pasos), `SignOutButton` (confirmación de `Ajustes`) y `ProfileScreen` provisional.
- `PasswordRuleList` pasó a `password_rules.dart` (la comparten `Registro` y la recuperación).
- Pruebas: `session_flow_test.dart` (13), `session_api_test.dart` (8) y 4 del repositorio → 124/124.

**Decisiones (con su porqué)**
- **Después del login navega la guardia**, no la pantalla: el regreso a `?desde=` vive en un solo lugar.
- **El refresh solo termina la sesión con 400/401**: sin red o con un 5xx se conserva (L-16g, sesión siempre viva).
- **Cerrar sesión: primero a Inicio, después el logout**, para que la guardia no mande a "Iniciar sesión".
- **`auth.email_not_verified` → código nuevo + `Verificacion`**; si el reenvío responde `auth.resend_too_soon`, sirve el código que ya llegó.

**Self-tests**
- Refresh que devuelve `null` ante cualquier error → fallan "sin red" y "500".
- `logOut` sin revocar → falla "confirma, revoca en la API y vuelve a Inicio".

**Errores a evitar**
- Los scripts largos con comillas de Dart dentro de un heredoc de bash fallan al parsear: escribirlos con Write en el scratchpad.
- Al pasar a una pantalla con `context.go`, no hay botón de regreso: "Iniciar sesión" necesita su X hacia Inicio.

## T6 — HU-01/03/47 Registro, verificación y aviso de privacidad (21-Oct-2026, SCRUM-19/21/33)

**Qué se hizo**
- `lib/features/auth/`: `AuthRepository` (lanza `ApiFailure` tipado), `HttpAuthRepository` (`publicDioProvider`), `SignUpScreen` (campus en vivo, reglas de contraseña, consentimiento con enlaces), `VerificationScreen` (código, cuenta regresiva para reenviar), `WelcomeScreen` y pantallas legales.
- `assets/legal/{aviso-de-privacidad,terminos-y-condiciones}.md`: borradores (LFPDPPP, RN-40, RN-22, D-01), fuente única para la app y la landing; `LegalDocumentView` interpreta un Markdown mínimo.
- Pruebas: 4 del repositorio, 11 del flujo con la app completa y el router real, y 4 de contenido legal → 99/99.

**Decisiones (con su porqué)**
- **Navegar a `/bienvenida` antes de guardar la sesión**: así la guardia de visitante no redirige a Inicio antes de mostrar la bienvenida.
- **`SingleChildScrollView` + `Column` en formularios**, no `ListView` (que descarta los campos fuera de la vista; las pruebas no encontraban el botón).
- **`clockProvider`** inyectable para la cuenta regresiva.
- Los textos de las pantallas salen literalmente de la maqueta.

**Self-tests**
- Si se quita el consentimiento de `_canSubmit`, falla "sin aceptar el aviso y los términos no se puede crear".

**Errores a evitar**
- Riverpod 3 exporta `FutureProviderFamily` desde `package:flutter_riverpod/misc.dart`, no desde el archivo principal.
- Una prueba "sin nombres de personas" que busca nombres reales con una regex mete esos nombres al repo público: comprobar lo positivo (el responsable es el equipo).

## T5 — 02-01 Base de la app (21-Oct-2026, SCRUM-79)

**Qué se hizo**
- Tema de la maqueta: `MusubiColors` (ThemeExtension claro/oscuro con el mapa `dc-meta.dark`), `MusubiSizes`, `MusubiType`, Plus Jakarta Sans 400–800 empaquetada (TTF de `tokotype/PlusJakartaSans@18d1cd2`, OFL, registrada en `LicenseRegistry`).
- Navegación: `StatefulShellRoute` con Inicio, Se busca, Mensajes y Perfil + botón central Publicar (`MusubiBottomBar`); guardia pura `sessionRedirect` y regreso seguro (`AppRoutes.safeReturn`).
- Sesión: `SessionTokens`, `SecureTokenStore` (flutter_secure_storage 11.2.0), `SessionController` (Visitor/SignedIn; se lee en `main()` antes de pintar), `AuthInterceptor` (token solo hacia la API; una renovación por ola de 401).
- Errores: `ApiFailure.fromDio` (problem+json con `code`, `title` y `errors` por campo; `network.*` propios).
- Componentes: `MusubiButton`, `MusubiTextField`, `InlineMessage`, `LoadingView`, `EmptyView`, `ErrorView`.
- Seguridad (L-07): `test/security/android_config_test.dart` (backup, permisos, tráfico en claro, archivos sensibles).

**Decisiones (con su porqué)**
- **Fuente empaquetada** (no `google_fonts`): nada se descarga en tiempo de ejecución y la versión queda fija.
- **Sesión leída en `main()`**: sin pantalla "cargando sesión" ni redirecciones dobles.
- **Dos clientes HTTP**: `publicDioProvider` (sin sesión; renovación y `/auth`) y `dioProvider` (con interceptor).
- **Íconos Material outlined** en lugar de un paquete Lucide (sin dependencia nueva).
- **Sin SQLite en el MVP** (lineamiento 16 dice "si se requiere"); HU-53 confirmó el 08-Nov-2026 que no hay modo sin conexión y la caché local queda fuera del MVP.

**Self-tests**
- Interceptor que acepta cualquier host → "nunca envía el token a otro host" en rojo.

**Errores a evitar**
- **Deadlock en `QueuedInterceptor`**: reintentar con el mismo Dio dentro de `onError` deja el error del reintento esperando en la fila bloqueada (la prueba se colgó 30 s). El reintento sale por un cliente sin el interceptor.
- `FakeHttpAdapter.requests` guarda la misma `RequestOptions` que luego se modifica: para afirmar headers, capturarlos en el momento del envío.
- `flutter_secure_storage` 11 pide la plataforma Android 35 y Gradle se atora al instalarla (el mismo problema del `sdkmanager.bat` de T1): `android sdk install "platforms;android-35"` a mano. El APK de debug queda con `INTERNET` + `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (lo agrega AndroidX, con nivel de firma; no es peligroso).
- very_good_analysis exige tipo explícito en `static final` no obvios (`specify_nonobvious_property_types`) y no acepta `[Texto]` en dartdoc si no es un símbolo (`comment_references`).

## T4 — Backlog alineado con la maqueta (21-Oct-2026, SCRUM-75)

- **D-01 decidido por el usuario:** el pago es solo el de la maqueta (transferencia a la CLABE del vendedor o efectivo con código de entrega, sin comisión). HU-43 (Mercado Pago, SCRUM-55) queda fuera de alcance (etiqueta `fuera-de-alcance` + comentario en Jira) y la reemplaza **HU-55** (SCRUM-72). Constitución §1 (compartida) y §6/§11, 01-04 (`Payments:*` en lugar de `MercadoPago:*`), AGENTS, skills y Semgrep actualizados.
- **HU nuevas de la maqueta** (Historias en SCRUM con épica y etiqueta `maqueta`, sin sprint): HU-48 visitante (SCRUM-73), HU-49 populares (SCRUM-69), HU-50 inventario (SCRUM-67), HU-51 comparar/Avísame (SCRUM-70), HU-52 apartados QR (SCRUM-74), HU-53 favoritos (SCRUM-68), HU-54 modo noche (SCRUM-71), HU-55 pago (SCRUM-72). `docs/trazabilidad.md` pasa a 55 HU.
- Dependabot: `mongo` solo recibe parches de la línea 8.0 (`ignore` de minor/major); se cerró el PR que subía a 8.3.11.
- **Error a evitar:** el MCP de Atlassian da timeout en `createJiraIssue`/`editJiraIssue` aunque la operación sí se aplique. Antes de reintentar, buscar con JQL (`key > SCRUM-NN`): un reintento ciego duplicó HU-48 (la copia SCRUM-74 se reutilizó para HU-52).

## T3 — Maqueta, versionamiento y lineamientos (20-Oct-2026, SCRUM-66)

**Qué se hizo**
- Maqueta HTML del equipo en `docs/maqueta/musubi-prototipo.html` (60 pantallas en 10 secciones + guía de estilo; SHA-256 en su README). En `.gitattributes` va como `-text -diff linguist-documentation` para conservar los bytes.
- `docs/maqueta/README.md`: tokens de diseño, pantallas ↔ HU (propuesta), 7 funciones sin HU (G-01…G-07) y la decisión D-01 (pago).
- Constitución §1 (compartida, copiada del back): evaluación el **02-Dic-2026**; los lineamientos de la materia mandan; la app es igual a la maqueta. §6: diseño visual y datos locales → `NOTE (02-01)`.
- `docs/versionado.md` (sección compartida) + `test/versioning_test.dart` (la `version` de `pubspec.yaml`, hoy `0.1.0+1`, debe coincidir con la última fila de la matriz).
- 00-03: RNF-20/RNF-27 con la paleta y el área táctil de la maqueta; filas L-04 (fidelidad a la maqueta) y Versionamiento.

**Decisiones (con su porqué)**
- **Los lineamientos viven en el back y aquí se enlazan** (como `endpoints.md`): una sola tabla viva.
- **La maqueta se versiona en el repo** (y no solo en Drive): las specs citan pantallas por ID y el evaluador revisa el proyecto con prompts.
- La maqueta solo trae personas y correos ficticios (comparados contra los usuarios de Jira el 20-Oct-2026); su contraseña de demo no es una credencial.

**Pendientes / decisiones del usuario**
- **D-01:** la maqueta paga por transferencia (CLABE) o efectivo y "no cobra comisión"; HU-43 (Mercado Pago) no aparece. El lineamiento 4 impide quitar lo de la maqueta.
- **G-01…G-07** (visitante, populares, inventario, comparar/Avísame, apartados con QR, favoritos, modo noche) necesitan HU en Jira.
- Riesgo de calendario: una cuenta personal nueva de Google Play exige 14 días de prueba cerrada con 12 testers antes de producción; desde el 09-Nov el margen hacia el 02-Dic es corto.

## T2 — Publicación en GitHub (15-Oct-2026)

- Repos **públicos**: `https://github.com/Israel-Perez/musubi-app` (y `musubi-api`). En GitHub gratuito, público habilita la protección de rama, minutos de Actions ilimitados y secret scanning sin costo. La plantilla ya parte de que no hay nada secreto en el repo.
- **Sin nombres de personas en el repo público** (decisión del usuario): se quitaron del §1 de la constitución (sección compartida, los dos repos), del crédito del README y del prompt archivado. Los nombres viven en Jira y Confluence.
- **Commit inicial sin clave Jira** (decisión del usuario: la tarea de plantilla no tiene clave). Desde la primera HU, cada commit y PR empieza con `SCRUM-NN`.
- Protección de `main`: ver el README (sección "Protección de rama recomendada") y la configuración aplicada con `gh`.

## T1 — Plantilla inicial SDD + DevSecOps (15-Oct-2026)

**Qué se hizo**
- Proyecto creado con `flutter create --org com.musubi --project-name musubi_app --platforms android`; applicationId/namespace definitivos **`com.musubi.app`** (confirmados por el usuario antes de crear) y `MainActivity` movida a `com/musubi/app`.
- Arquitectura feature-first: `lib/app/` (MusubiApp, router), `lib/core/` (config, network, errors, theme), `lib/features/status/` (ping a la API: domain/data/presentation), convención en `lib/features/README.md`.
- Primera conexión con el back: `HttpStatusRepository` → `GET /api/v1/ping` (fila de `musubi-api/docs/endpoints.md`), con fake y una pantalla inicial que no se rompe sin API.
- Config por ambiente con `--dart-define-from-file` (`config/*.example.json` versionados; los reales, ignorados) + `AppConfig.parse` (HTTPS fuera de dev) + `network_security_config` (release sin tráfico en claro; debug/profile solo `10.0.2.2`). `allowBackup=false`.
- Gobernanza: constitución (§1–§5 copiadas byte a byte de `musubi-api`), plantilla, `docs/modulos.md` (compartidos), specs 00-01…00-04 y 01-01…01-05, `AGENTS.md`, `CLAUDE.md`, `docs/trazabilidad.md` (47 HU).
- Guardarraíles: `analysis_options.yaml` estricto (`todo: error`), critic B1–B4, Semgrep (5 reglas generic), CI de 5 jobs, Dependabot (pub/actions con `cooldown`), plantilla de PR.
- Claude Code: 3 agentes (revisores con solo lectura forzada por `disallowedTools` + hook PowerShell idéntico al del back) y 9 skills (8 comunes + `api-contract`).
- El prompt original de la plantilla está archivado en `musubi-api/docs/bitacora/prompt-plantilla-inicial.md`.

**Versiones medidas (15-Oct-2026)**
- Flutter 3.47.7 (stable, rev abaf9c5237) · Dart 3.13.5 · DevTools 2.60.0.
- Android: platform `android-36`, build-tools 36.1.0, NDK 28.2.13676358, AGP 9.1.0, Gradle 9.3.1, Kotlin 2.4.0, JDK 17.0.20 (Microsoft OpenJDK); `minSdk` 24, `targetSdk`/`compileSdk` 36 (de `FlutterExtension.kt`, verificado en el APK con aapt2).
- Paquetes: flutter_riverpod 3.4.3 (MIT), go_router 18.1.0 (BSD-3), dio 5.11.1 (MIT), very_good_analysis 11.0.0 (MIT); licencias leídas del pub cache.
- CI: checkout v7.0.1, subosito/flutter-action v2.23.0, setup-java v6.1.0, setup-python v7.0.0, upload-artifact v7.0.2 (SHAs en `ci-pr.yml`); Semgrep 1.181.0.

**Decisiones (con su porqué)**
- **Riverpod** (sin codegen), **go_router** y **dio**: aprobados por el usuario. Riverpod por los overrides en pruebas y por tener menos código repetitivo que Bloc.
- **very_good_analysis 11**: exige `const new(...)` (sintaxis de Dart 3.13). Se mantiene y `dart fix --apply` la corrige. **Revisar con el equipo:** los tutoriales usan la forma clásica.
- **Repositorio que no lanza** (devuelve `ApiStatus` sealed): la UI no necesita `try/catch` y nunca se rompe por la red.
- **`appConfigProvider` sin valor por defecto**: obliga a configurar en `main` (fail-fast) y en cada prueba.
- **`targetSdk` desde el plugin de Flutter** (no fijado a mano): hoy vale 36; se verifica en el APK con cada actualización de Flutter.
- **Firebase** (HU-31/02-01): `firebase_options.dart` y `google-services.json` ignorados desde ya; en CI se regeneran desde secretos en los jobs que compilan (política completa en la skill `critic-guardrails`). Pedido del usuario.
- **`build-apk` solo en push a `main`** con la condición exacta `github.event_name == 'push' && github.ref == 'refs/heads/main'` (pedido del usuario).
- Textos de la UI con acentos correctos (RNF-18); comentarios en ASCII por consistencia con los scripts.
- Se quitaron `cupertino_icons` (solo Android) y `flutter_lints` (reemplazado).

**Self-tests (los guardarraíles muerden)**
- critic con un scratch → `FAIL (7 bloqueantes, 1 aviso)`: B1, B2 (APP_USR-, `--dart-define …TOKEN`, `fromEnvironment('…KEY')`), B3, B4 (`catch (e) {}` y `catch (_)` sin uso); el `catch` de control que traduce el error **no** se marcó.
- Semgrep con un scratch → 5/5 reglas; sobre el repo, con `--config=auto`, 0.
- Hook `readonly-git-guard.ps1`: mismo archivo y mismos 12 casos que en el back.
- `flutter analyze` con un archivo de prueba: `todo: error` solo marca "TODO"; `flutter_style_todos` marca "Todo"/"todo" al inicio de un comentario.

**Errores a evitar**
- `sdkmanager.bat` (obsoleto) parte `platforms;android-36` en el `;` → "Package not found". Usar `android sdk install`. AGP tampoco pudo autoinstalar el NDK por la misma causa → instalarlo a mano.
- `flutter build … | tail` dio "exit 0" con FAILURE de Gradle: revisar el exit de Flutter o "√ Built".
- `flutter pub add --dev "integration_test:{sdk: flutter}"` falla en Git Bash: editar `pubspec.yaml`.
- En Riverpod 3, leer un provider `autoDispose` en `ProviderContainer.test` sin `listen` lo destruye entre lecturas.

**Confluence (15-Oct-2026)**
- Publicado con confirmación del usuario en el espacio `DDS` ("Desarrollo de software") de `uttt-startup-musubi.atlassian.net`: página padre "MUSUBI · Documentación técnica" (id 4947970) con las hijas "00 · Constitución y gobernanza SDD", "01 · Fundación musubi-api", "01 · Fundación musubi-app", "Catálogo de endpoints" y "Trazabilidad HU ↔ specs".
- Regla: las páginas resumen y **enlazan** al repo; nunca copian tablas vivas. Los enlaces a GitHub funcionan después del primer push. Al cerrar una fase o HU relevante, actualizar el resumen de la página correspondiente.

**Pendientes con dueño**
- `02-01`: navegación por módulos, componentes base, paleta y contraste (RNF-20), tamaños (RNF-27), Crashlytics (`NOTE (02-01)`), timeouts medidos, cobertura con umbral.
- `02-02`: firma de subida (`NOTE (02-02)`), ficha de Google Play, prueba cerrada (09-Nov-2026), despliegue desde GitHub y tag de versión (`docs/versionado.md`).
- `HU-02`: sesión, `flutter_secure_storage`, interceptor del token (`NOTE (HU-02)`). `HU-20`: SignalR. `HU-31`: FCM + secretos de Firebase en el CI.
- Equipo: roles PO/SM, revisores, umbrales "Por definir con el PO", protección de `main` en GitHub y la clave Jira de la tarea de plantilla (commit `SCRUM-XX`).
