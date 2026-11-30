import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/app/musubi_app.dart';
import 'package:musubi_app/app/router.dart';
import 'package:musubi_app/core/session/session_controller.dart';
import 'package:musubi_app/core/widgets/musubi_controls.dart';
import 'package:musubi_app/features/auth/presentation/auth_providers.dart';
import 'package:musubi_app/features/status/domain/api_status.dart';
import 'package:musubi_app/features/status/presentation/status_providers.dart';

import '../../../helpers/fake_account_repository.dart';
import '../../../helpers/fake_status_repository.dart';
import '../../../helpers/in_memory_token_store.dart';

// SCRUM-131 (MASVS-AUTH-2): Ajustes → Privacidad → "Verificación en dos
// pasos". Encenderla y apagarla pide la contrasena actual.
void main() {
  late FakeAccountRepository account;

  Future<void> open(WidgetTester tester, {bool enabled = false}) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    account = FakeAccountRepository()..twoStep = enabled;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountRepositoryProvider.overrideWithValue(account),
          statusRepositoryProvider.overrideWithValue(
            FakeStatusRepository([const ApiOnline(version: 'v1')]),
          ),
          tokenStoreProvider.overrideWithValue(
            InMemoryTokenStore(testTokens()),
          ),
          initialSessionTokensProvider.overrideWithValue(testTokens()),
        ],
        child: const MusubiApp(),
      ),
    );
    ProviderScope.containerOf(tester.element(find.byType(MusubiApp)))
        .read(routerProvider)
        .go(AppRoutes.settings);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Privacidad').last);
    await tester.tap(find.text('Privacidad').last);
    await tester.pumpAndSettle();
  }

  bool switchValue(WidgetTester tester) => tester
      .widget<MusubiSwitch>(find.byKey(const Key('privacy-two-step')))
      .value;

  Future<void> toggle(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('privacy-two-step')));
    await tester.tap(find.byKey(const Key('privacy-two-step')));
    await tester.pumpAndSettle();
    expect(find.text('Confirma tu contraseña'), findsOneWidget);
  }

  Future<void> submit(WidgetTester tester, String password) async {
    await tester.enterText(
      find.byKey(const Key('two-step-password')),
      password,
    );
    await tester.tap(find.byKey(const Key('two-step-password-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('se enciende con la contrasena', (tester) async {
    await open(tester);
    expect(find.text('Verificación en dos pasos'), findsOneWidget);
    expect(switchValue(tester), isFalse);

    await toggle(tester);
    expect(find.text('Encender'), findsOneWidget);
    await submit(tester, FakeAccountRepository.password);

    expect(account.twoStep, isTrue);
    expect(switchValue(tester), isTrue);
    expect(
      find.text('Listo: al iniciar sesión te pediremos un código de tu correo'),
      findsOneWidget,
    );
  });

  testWidgets('con la contrasena equivocada no cambia nada', (tester) async {
    await open(tester);

    await toggle(tester);
    await submit(tester, 'otra2026clave');

    expect(find.text('La contraseña no es correcta.'), findsOneWidget);
    expect(account.twoStep, isFalse);
  });

  testWidgets('encendida, se apaga con la contrasena', (tester) async {
    await open(tester, enabled: true);
    expect(switchValue(tester), isTrue);

    await toggle(tester);
    expect(find.text('Apagar'), findsOneWidget);
    await submit(tester, FakeAccountRepository.password);

    expect(account.twoStep, isFalse);
    expect(switchValue(tester), isFalse);
  });
}
