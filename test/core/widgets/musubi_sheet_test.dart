import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musubi_app/core/theme/app_theme.dart';
import 'package:musubi_app/core/widgets/musubi_sheet.dart';

/// SCRUM-130: con el teclado abierto, la hoja sube por encima de el y se ve lo
/// que se escribe ("Confirma tu contraseña" al eliminar la cuenta).
void main() {
  Future<void> pumpSheet(
    WidgetTester tester, {
    required double keyboard,
  }) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
            child: const Scaffold(
              resizeToAvoidBottomInset: false,
              body: Align(
                alignment: Alignment.bottomCenter,
                child: MusubiSheet(
                  style: MusubiSheetStyle.screen,
                  child: TextField(key: Key('campo')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('sin teclado, la hoja llega al borde de abajo', (tester) async {
    await pumpSheet(tester, keyboard: 0);

    expect(tester.getRect(find.byType(MusubiSheet)).bottom, 844);
  });

  testWidgets('con teclado, el campo queda arriba del teclado', (tester) async {
    await pumpSheet(tester, keyboard: 300);

    expect(
      tester.getRect(find.byKey(const Key('campo'))).bottom,
      lessThanOrEqualTo(844 - 300),
    );
  });
}
