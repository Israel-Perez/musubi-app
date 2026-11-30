@Tags(['integration', 'security'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/core/errors/api_failure.dart';
import 'package:musubi_app/features/auth/domain/auth_models.dart';
import 'package:musubi_app/features/auth/presentation/auth_providers.dart';

import 'support/live_api.dart';

/// SCRUM-131 contra la API real: `Privacidad` → "Verificación en dos pasos"
/// (encender y apagar con la contrasena), el segundo paso de
/// `Iniciar-sesion` con el codigo del correo y el bloqueo tras 5 contrasenas
/// equivocadas (MASVS-AUTH-2, ASVS V2.2.1).
void main() {
  group('Verificacion en dos pasos contra la API real', skip: liveSkip, () {
    Future<String> codeOf(Future<Object?> call) async {
      try {
        await call;
      } on ApiFailure catch (failure) {
        return failure.code;
      }
      return 'sin error';
    }

    test('encenderla, entrar con el codigo del correo y apagarla', () async {
      final ana = await liveUser();
      addTearDown(ana.dispose);
      final account = ana.read(accountRepositoryProvider);
      final phone = LiveSession.visitor();
      addTearDown(phone.dispose);
      final auth = phone.read(authRepositoryProvider);

      expect(await account.twoStepEnabled(), isFalse);
      expect(
        await codeOf(account.setTwoStep(enabled: true, password: 'otra2026')),
        'auth.wrong_password',
      );
      expect(
        await account.setTwoStep(enabled: true, password: livePassword),
        isTrue,
      );
      expect(await account.twoStepEnabled(), isTrue);

      // La contrasena correcta ya no abre la sesion: manda el codigo.
      final previous = await liveCodeFor(ana.email);
      await expectLater(
        auth.signIn(email: ana.email, password: livePassword),
        throwsA(
          isA<TwoStepRequired>().having((c) => c.email, 'email', ana.email),
        ),
      );
      final code = await liveCodeFor(ana.email, after: previous);
      expect(
        await codeOf(
          auth.confirmTwoStep(
            email: ana.email,
            code: code == '000000' ? '111111' : '000000',
          ),
        ),
        'auth.invalid_code',
      );
      final session = await auth.confirmTwoStep(email: ana.email, code: code);
      expect(session.user.email, ana.email);
      expect(session.tokens.accessToken, isNotEmpty);

      expect(
        await account.setTwoStep(enabled: false, password: livePassword),
        isFalse,
      );
      final direct = await auth.signIn(
        email: ana.email,
        password: livePassword,
      );
      expect(direct.user.email, ana.email);
    });

    test('5 contrasenas equivocadas bloquean el correo', () async {
      final visitor = LiveSession.visitor();
      addTearDown(visitor.dispose);
      final auth = visitor.read(authRepositoryProvider);
      // Un correo sin cuenta: se bloquea igual (no revela cuales existen).
      final email = liveEmail('bloqueo');

      for (var i = 1; i < 5; i++) {
        expect(
          await codeOf(auth.signIn(email: email, password: 'otra2026clave')),
          'auth.invalid_credentials',
        );
      }

      expect(
        await codeOf(auth.signIn(email: email, password: 'otra2026clave')),
        'auth.login_locked',
      );
    });
  });
}
