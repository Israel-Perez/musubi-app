import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/app/live_app.dart';
import 'package:musubi_app/core/platform/device_integrity.dart';
import 'package:musubi_app/core/theme/app_theme.dart';
import 'package:musubi_app/features/notifications/presentation/notification_providers.dart';

class _FakeIntegrity implements DeviceIntegrity {
  new({required this.rooted});

  final bool rooted;

  @override
  Future<bool> isRooted() async => rooted;
}

/// SCRUM-131 (MASVS-RESILIENCE-1): con root, la app lo avisa al abrir; sin
/// root, nada.
void main() {
  Future<void> open(WidgetTester tester, {required bool rooted}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceIntegrityProvider.overrideWithValue(
            _FakeIntegrity(rooted: rooted),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            ref.watch(rootWarningProvider);
            return MaterialApp(
              theme: AppTheme.light(),
              scaffoldMessengerKey: ref.watch(scaffoldMessengerKeyProvider),
              home: const Scaffold(body: SizedBox.shrink()),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
  }

  testWidgets('con root lo avisa', (tester) async {
    await open(tester, rooted: true);

    expect(find.text(rootWarning), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('sin root no dice nada', (tester) async {
    await open(tester, rooted: false);

    expect(find.text(rootWarning), findsNothing);
  });
}
