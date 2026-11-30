# HU-02 — Iniciar y cerrar sesión (app)

**HU / Jira / Sprint / Módulo / Contraparte:** HU-02 / SCRUM-20 (ampliación: SCRUM-131) / S2 / M-01 / [musubi-api:HU-02](https://github.com/Israel-Perez/musubi-api/tree/main/specs/m01-auth/HU-02-iniciar-cerrar-sesion)

## Contexto
Pantallas `Iniciar-sesion` e `Iniciar-sesion-error` de la maqueta, más el botón "Cerrar sesión" con su confirmación (pantalla `Ajustes`). La sesión no caduca mientras se use la app (L-16g): el `AuthInterceptor` de 02-01 la renueva con el refresh token. **Depende de**: `02-01`, `HU-01` y `HU-03`.

## Requisitos
1. **Iniciar sesión:**
   - textos: "Hola de nuevo", "Entra con tu correo institucional.", "¿Olvidaste tu contraseña?" y "¿Eres nuevo en Musubi? Crea tu cuenta";
   - el botón se activa con correo y contraseña;
   - al entrar, la guardia del router lleva a `?desde=` (solo rutas internas conocidas) o a Inicio.
2. **Errores:**
   - credenciales incorrectas → aviso "No pudimos iniciar sesión" con el mensaje de la API y la pista "Revisa mayúsculas, minúsculas y números." en la contraseña;
   - sin red o cuenta suspendida → el mismo aviso con su mensaje; el formulario se conserva.
3. **Cuenta sin verificar** (`auth.email_not_verified`): se pide un código nuevo y se abre `Verificacion` con ese correo. Si ya se pidió uno hace menos de 60 s, sirve el que llegó.
4. **Renovación:** `sessionRefresherProvider` usa `POST /api/v1/auth/refresh`. Un 400/401 termina la sesión (pasa a visitante); sin red o con un 5xx la sesión se conserva y la petición falla normal.
5. **Cerrar sesión (L-10):**
   - confirmación "¿Cerrar sesión?" con el texto de la maqueta;
   - se revoca la sesión en la API y se borran los tokens del dispositivo; sin red se cierra igual en el dispositivo;
   - vuelve a Inicio con el aviso "Cerraste sesión. ¡Vuelve pronto!".
6. Si se llegó a "Iniciar sesión" por la guardia, una X lleva a Inicio.

## Diseño
- `lib/core/session/session_api.dart`: `SessionApi` (`refresh`, `revoke`), `HttpSessionApi` sobre `publicDioProvider` y `sessionApiProvider`.
- `SessionController.logOut` (revoca y borra). `signOut` queda como el fin local que usa el interceptor.
- `SessionTokens.fromApi` lee la `SessionResponse` y lo comparten el repositorio y la renovación.
- `AuthRepository.signIn`. Pantallas `sign_in_screen.dart` y `sign_out_button.dart`.
- `lib/features/profile/presentation/profile_screen.dart`: Perfil provisional con "Cerrar sesión" (`NOTE (HU-04)` para el perfil; `NOTE (HU-54)` para mover el botón a `Ajustes`, como en la maqueta).

## Contratos
Filas `POST /api/v1/auth/login`, `POST /api/v1/auth/refresh` y `POST /api/v1/auth/logout` de `musubi-api/docs/endpoints.md` (constantes en `lib/core/network/api_paths.dart`).

## Tests
- `test/features/auth/presentation/session_flow_test.dart` (8 de esta HU):
  - entra y vuelve a la sección que pidió la sesión;
  - credenciales incorrectas;
  - cuenta sin verificar → verificación;
  - sin red;
  - botón habilitado solo con los dos campos;
  - la X lleva a Inicio;
  - cerrar sesión (confirmar y cancelar).
- `test/core/session/session_api_test.dart` (8): refresh (rota, 401, sin red, 500), revoke (204, sin red) y `logOut` (con y sin red).
- `test/features/auth/data/http_auth_repository_test.dart`: login (forma de sesión y error tipado).
- Self-tests (21-Oct-2026):
  - si el refresh devuelve `null` ante cualquier error, fallan los casos "sin red" y "500";
  - si `logOut` no revoca, falla "confirma, revoca en la API y vuelve a Inicio".

## Criterios
- `dart format` sin cambios · `flutter analyze` 0 · `flutter test` 124/124 · critic PASS · Semgrep 0 · APK de debug OK.

## Límites
- Si no hay red al cerrar sesión, el refresh token sigue vivo en el servidor hasta que vence (60 días), pero ya no existe en el dispositivo.
- El perfil real llega con HU-04.

## Ampliación SCRUM-131: bloqueo por intentos y verificación en dos pasos (30-Nov-2026)

### Contexto
La API agrega el bloqueo por intentos y la verificación en dos pasos opcional (ver [musubi-api:HU-02](https://github.com/Israel-Perez/musubi-api/tree/main/specs/m01-auth/HU-02-iniciar-cerrar-sesion), requisitos 8 a 10). La app muestra el bloqueo, pide el código y deja encenderla o apagarla.

### Requisitos
7. **Bloqueo** (`auth.login_locked`): "Iniciar sesión" muestra el aviso con el mensaje de la API y conserva el formulario.
8. **Segundo paso:**
   - si la cuenta usa dos pasos, el login responde 202 y la app abre `Verificación en dos pasos` (`/iniciar-sesion/codigo`) con el correo;
   - el código de 6 dígitos se escribe o se pega ("Pegar código"); "Entrar" abre la sesión y saluda "¡Hola, <nombre>! Ya estás dentro de Musubi.";
   - "Reenviar código" vuelve a iniciar sesión con la contraseña que se escribió (respeta la espera de 60 s) y avisa "Te enviamos un código nuevo";
   - si se llega a la pantalla sin un inicio pendiente, pide "Primero inicia sesión".
9. **Ajuste:** en Privacidad → Seguridad, el interruptor "Verificación en dos pasos" lee el estado de la API; encender o apagar pide la contraseña en una hoja ("Encender" o "Apagar"). Con la contraseña equivocada no cambia nada.

### Diseño
- `TwoStepRequired` (excepción de dominio) en `auth_models.dart`; `HttpAuthRepository.signIn` la lanza con el 202 y `confirmTwoStep` hace el segundo paso.
- `two_step_screen.dart` y la ruta `AppRoutes.twoStep`; `sign_in_screen.dart` atrapa `TwoStepRequired`.
- `privacy_screen.dart` (`_TwoStepRow`) con `ConfirmPasswordSheet` (`delete_account.dart`), que ahora recibe `onConfirm`, `message` y `actionLabel`.
- `HttpAccountRepository`: `twoStep` y `setTwoStep`. Rutas en `api_paths.dart`: `authLoginTwoStep` y `accountTwoStep`.

### Contratos
Filas `POST /api/v1/auth/login` (202 y 429), `POST /api/v1/auth/login/two-step`, `GET /api/v1/account/two-step` y `PUT /api/v1/account/two-step` de `musubi-api/docs/endpoints.md`.

### Tests
- `test/features/auth/presentation/session_flow_test.dart` (3 de esta ampliación): con dos pasos pide el código y luego entra; "Reenviar código" vuelve a iniciar sesión; el bloqueo muestra el aviso.
- `test/features/auth/presentation/two_step_settings_test.dart` (3): se enciende con la contraseña; con la contraseña equivocada no cambia nada; encendida, se apaga.
- `test/features/auth/data/http_auth_repository_test.dart` (3): el 202 es `TwoStepRequired`; el segundo paso manda correo y código y lee la sesión; el bloqueo llega como `ApiFailure`.
- `test/features/auth/data/http_account_repository_test.dart` (2): GET lee el estado; PUT manda el estado y la contraseña.
- `test/integration/two_step_flow_test.dart` (2, contra la API real): encenderla, entrar con el código del correo y apagarla; 5 contraseñas equivocadas bloquean el correo.

### Criterios
- `flutter analyze` sin hallazgos · `flutter test` 938 en verde (72 de integración se saltan sin API) · `run_integration_tests.ps1` 213 en verde con `integration-coverage: OK` (30-Nov-2026, `41795a6`).
- En la prueba cerrada de Google Play desde la `1.0.0+17`.

### Límites
- El código llega al correo institucional; la app solo abre la app de correo si hay una instalada.

## Aprobación y Control de Cambios
- **Estado:** 🚧 Borrador con evidencia
- **Revisores:** Pendiente de designar (1 integrante distinto del autor)
- **Fecha:** 21-Oct-2026
- **Detalle:** Sprint movido de S1 a S2 (sprint activo en Jira).
- **30-Nov-2026 (SCRUM-131):** ampliación con el bloqueo por intentos y la verificación en dos pasos (requisitos 7 a 9). La sección se escribió después de implementarlas, cuando la auditoría encontró que la spec no las describía.
