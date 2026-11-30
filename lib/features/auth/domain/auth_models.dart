import 'package:flutter/foundation.dart';
import 'package:musubi_app/core/session/session_tokens.dart';

/// Campus detectado por el dominio del correo ("Campus detectado: UTTT").
@immutable
class Campus {
  const new({required this.shortName, required this.name});

  final String shortName;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is Campus && other.shortName == shortName && other.name == name;

  @override
  int get hashCode => Object.hash(shortName, name);
}

/// SCRUM-131: la contrasena es correcta, pero la cuenta usa la verificacion en
/// dos pasos y la API ya mando el codigo al correo (`202` de
/// `POST /auth/login`). No es un error: la pantalla abre "Revisa tu correo".
@immutable
class TwoStepRequired implements Exception {
  const new({required this.email, required this.resendAvailableAt});

  final String email;
  final DateTime resendAvailableAt;
}

/// Lo que necesita la pantalla del segundo paso. La contrasena solo vive en
/// memoria mientras la pantalla esta abierta: "Reenviar codigo" vuelve a
/// iniciar sesion con ella (la API manda un codigo por minuto como maximo).
@immutable
class TwoStepLogin {
  const new({
    required this.email,
    required this.password,
    required this.resendAvailableAt,
  });

  final String email;
  final String password;
  final DateTime resendAvailableAt;
}

/// Cuenta creada: falta verificar el correo (HU-03).
@immutable
class Registration {
  const new({
    required this.email,
    required this.codeExpiresAt,
    required this.resendAvailableAt,
  });

  final String email;
  final DateTime codeExpiresAt;
  final DateTime resendAvailableAt;
}

/// Usuario de la sesion (pantalla "Verificacion-lista").
@immutable
class AuthUser {
  const new({
    required this.id,
    required this.fullName,
    required this.email,
    required this.emailVerified,
    required this.campus,
  });

  final String id;
  final String fullName;
  final String email;
  final bool emailVerified;
  final Campus campus;

  /// Primer nombre para saludar ("Listo, Ana").
  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  /// Iniciales del avatar ("AR").
  String get initials => initialsOf(fullName);
}

/// Sesion recien abierta: tokens + usuario.
@immutable
class SignedInSession {
  const new({required this.tokens, required this.user});

  final SessionTokens tokens;
  final AuthUser user;
}
