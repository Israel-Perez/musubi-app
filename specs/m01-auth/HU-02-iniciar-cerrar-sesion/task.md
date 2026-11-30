# HU-02 — Iniciar y cerrar sesión (tareas, app)

## T1 — Iniciar sesión, renovar y cerrar sesión
- **Crear:** `session_api.dart`, `sign_in_screen.dart`, `sign_out_button.dart` y `profile_screen.dart`; `logOut` en `SessionController`; `signIn` en el repositorio.
- **Verificar:** `session_flow_test.dart`, `session_api_test.dart`, `http_auth_repository_test.dart` y los dos self-tests.
- **Estado:** ✅ Hecho (21-Oct-2026).

## T2 — Bloqueo y verificación en dos pasos (SCRUM-131)
- **Crear:** `TwoStepRequired`, `confirmTwoStep`, `two_step_screen.dart` y su ruta; el interruptor en `privacy_screen.dart`; `twoStep`/`setTwoStep` en `HttpAccountRepository`; las rutas en `api_paths.dart`.
- **Verificar:** `session_flow_test.dart`, `two_step_settings_test.dart`, `http_auth_repository_test.dart`, `http_account_repository_test.dart` y `test/integration/two_step_flow_test.dart`.
- **Estado:** ✅ Hecho (30-Nov-2026; app `1.0.0+17`).

## Pendientes
- `NOTE (HU-04)`: perfil real.
- `NOTE (HU-54)`: "Cerrar sesión" pasa a la pantalla `Ajustes`.
