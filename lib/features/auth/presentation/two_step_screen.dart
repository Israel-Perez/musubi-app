import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:musubi_app/app/router.dart';
import 'package:musubi_app/core/errors/api_failure.dart';
import 'package:musubi_app/core/platform/email_inbox.dart';
import 'package:musubi_app/core/session/session_controller.dart';
import 'package:musubi_app/core/theme/app_theme.dart';
import 'package:musubi_app/core/theme/musubi_tokens.dart';
import 'package:musubi_app/core/widgets/css_line_box.dart';
import 'package:musubi_app/core/widgets/feedback_views.dart';
import 'package:musubi_app/core/widgets/musubi_button.dart';
import 'package:musubi_app/core/widgets/musubi_icon.dart';
import 'package:musubi_app/core/widgets/musubi_icons.dart';
import 'package:musubi_app/core/widgets/musubi_snack.dart';
import 'package:musubi_app/core/widgets/otp_field.dart';
import 'package:musubi_app/core/widgets/pressable.dart';
import 'package:musubi_app/core/widgets/top_bar.dart';
import 'package:musubi_app/features/auth/domain/auth_models.dart';
import 'package:musubi_app/features/auth/presentation/auth_layout.dart';
import 'package:musubi_app/features/auth/presentation/auth_providers.dart';

/// SCRUM-131 (MASVS-AUTH-2): el segundo paso del inicio de sesion. Con la
/// verificacion en dos pasos encendida, la contrasena correcta solo manda un
/// codigo de 6 digitos al correo institucional; esta pantalla lo pide (mismas
/// piezas que `Verificacion`) y abre la sesion.
class TwoStepScreen extends ConsumerStatefulWidget {
  const new({required this.login, super.key});

  /// `null` si se llego sin pasar por "Iniciar sesion".
  final TwoStepLogin? login;

  @override
  ConsumerState<TwoStepScreen> createState() => _TwoStepScreenState();
}

class _TwoStepScreenState extends ConsumerState<TwoStepScreen> {
  final _code = TextEditingController();
  Timer? _ticker;
  late DateTime _resendAt =
      widget.login?.resendAvailableAt ?? DateTime.now().toUtc();
  Duration _remaining = Duration.zero;
  bool _verifying = false;
  bool _verified = false;
  bool _resending = false;
  ApiFailure? _failure;
  Object? _shake;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
    _tick();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _tick() {
    final left = _resendAt.difference(ref.read(clockProvider)());
    setState(() => _remaining = left.isNegative ? Duration.zero : left);
  }

  void _snack(
    String message, {
    MusubiIconData icon = MusubiIcons.circleAlert,
    SnackTone tone = SnackTone.warn,
    String? actionLabel,
    VoidCallback? onAction,
  }) => showMusubiSnack(
    ScaffoldMessenger.of(context),
    message,
    icon: icon,
    tone: tone,
    actionLabel: actionLabel,
    onAction: onAction,
    bottomOffset: AuthLayout.actionsHeight,
  );

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (!mounted) return;
    if (digits.length >= 6) {
      _code.text = digits.substring(0, 6);
    } else {
      _snack('No encontramos un código de 6 dígitos para pegar.');
    }
  }

  Future<void> _enter(SignedInSession signedIn) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _verified = true);
    // La guardia saca de esta pantalla de visitante hacia `?desde=`.
    await ref.read(sessionControllerProvider.notifier).signIn(signedIn.tokens);
    showMusubiSnack(
      messenger,
      '¡Hola, ${signedIn.user.firstName}! Ya estás dentro de Musubi.',
    );
  }

  Future<void> _verify(TwoStepLogin login) async {
    if (_verifying) return;
    final missing = 6 - _code.text.length;
    if (missing > 0) {
      setState(() => _shake = Object());
      _snack(
        'Te faltan $missing ${missing == 1 ? 'dígito' : 'dígitos'}',
        actionLabel: 'Pegar código',
        onAction: () => unawaited(_paste()),
      );
      return;
    }
    setState(() {
      _verifying = true;
      _failure = null;
    });
    try {
      final signedIn = await ref
          .read(authRepositoryProvider)
          .confirmTwoStep(email: login.email, code: _code.text);
      if (!mounted) return;
      await _enter(signedIn);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _failure = failure;
        _shake = Object();
      });
      if (_isCodeFailure(failure)) {
        _snack(failure.fieldError('code') ?? failure.message);
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  /// Otro codigo: vuelve a iniciar sesion con la misma contrasena.
  Future<void> _resend(TwoStepLogin login) async {
    setState(() {
      _resending = true;
      _failure = null;
    });
    try {
      final signedIn = await ref
          .read(authRepositoryProvider)
          .signIn(email: login.email, password: login.password);
      // Ya no pide el codigo (se apago en otro telefono): entra directo.
      if (mounted) await _enter(signedIn);
    } on TwoStepRequired catch (challenge) {
      if (!mounted) return;
      setState(() {
        _resendAt = challenge.resendAvailableAt;
        _code.clear();
      });
      _tick();
      _snack(
        'Te enviamos un código nuevo',
        icon: MusubiIcons.check,
        tone: SnackTone.success,
      );
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _openInbox() async {
    final opened = await ref.read(emailInboxProvider).open();
    if (!opened && mounted) {
      _snack('No encontramos una app de correo en tu teléfono.');
    }
  }

  static bool _isCodeFailure(ApiFailure failure) =>
      failure.code == 'auth.invalid_code' || failure.fieldError('code') != null;

  String get _countdown {
    final minutes = _remaining.inMinutes;
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.signIn);

  @override
  Widget build(BuildContext context) {
    final login = widget.login;
    final c = context.musubi;
    if (login == null) {
      return Scaffold(
        body: Column(
          children: [
            MusubiTopBar(onBack: () => context.go(AppRoutes.signIn)),
            Expanded(
              child: EmptyView(
                title: 'Primero inicia sesión',
                message:
                    'Escribe tu correo y tu contraseña para recibir '
                    'el código.',
                icon: MusubiIcons.shieldCheck,
                actionLabel: 'Iniciar sesión',
                onAction: () => context.go(AppRoutes.signIn),
              ),
            ),
          ],
        ),
      );
    }

    final failure = _failure;
    final small = MusubiType.style(
      13,
      weight: FontWeight.w600,
      color: c.textSecondary,
    );

    return AuthLayout(
      onBack: _back,
      trailing: const Eyebrow('Verificación en dos pasos'),
      actions: [
        MusubiButton(
          key: const Key('two-step-submit'),
          label: 'Entrar',
          loading: _verifying || _verified,
          loadingLabel: 'Entrando…',
          onPressed: () => _verify(login),
        ),
        MusubiButton(
          label: 'Abrir mi correo',
          kind: MusubiButtonKind.quiet,
          height: MusubiSizes.buttonHeightSmall,
          icon: MusubiIcons.externalLink,
          iconSize: 17,
          foreground: c.textPrimary,
          fontSize: 14,
          gap: 6,
          onPressed: _openInbox,
        ),
      ],
      children: [
        AuthHeading(
          top: 6,
          gap: 8,
          size: 26,
          title: 'Revisa tu correo',
          leading: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: c.brandSoft,
                borderRadius: BorderRadius.circular(MusubiSizes.radiusButton),
              ),
              child: Center(
                child: FloatY(
                  child: MusubiIcon(
                    MusubiIcons.shieldCheck,
                    size: 26,
                    strokeWidth: 1.8,
                    color: c.brandText,
                  ),
                ),
              ),
            ),
          ),
          subtitle: TextSpan(
            children: [
              const TextSpan(
                text: 'Por seguridad, te enviamos un código de 6 dígitos a ',
              ),
              TextSpan(
                text: login.email,
                style: TextStyle(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const TextSpan(text: '. Escríbelo para entrar.'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CssLineBox(
                fontSize: 13,
                child: Text(
                  'Código para entrar',
                  style: MusubiType.label.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: 10),
              OtpField(
                controller: _code,
                fieldKey: const Key('two-step-code'),
                autofocus: true,
                verified: _verified,
                shakeTrigger: _shake,
                onCompleted: (_) => unawaited(_verify(login)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: MusubiSizes.minTouch,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _remaining > Duration.zero
                      ? Row(
                          key: const Key('two-step-countdown'),
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            MusubiIcon(
                              MusubiIcons.clock,
                              size: 15,
                              color: c.textSecondary,
                            ),
                            CssLineBox(
                              fontSize: 13,
                              child: Text(
                                'Reenviar código en $_countdown',
                                style: small,
                              ),
                            ),
                          ],
                        )
                      : Pressable(
                          onTap: _resending ? null : () => _resend(login),
                          semanticLabel: 'Reenviar código',
                          builder: (context, _) => Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              MusubiIcon(
                                MusubiIcons.clock,
                                size: 15,
                                color: c.brandText,
                              ),
                              Text(
                                'Reenviar código',
                                style: small.copyWith(color: c.brandText),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '¿No lo ves? Revisa tu carpeta de spam o correo no deseado. '
                'Si no fuiste tú, cambia tu contraseña.',
                style: MusubiType.style(13, line: 18, color: c.textSecondary),
              ),
              if (failure != null && !_isCodeFailure(failure)) ...[
                const SizedBox(height: MusubiSizes.space2),
                InlineMessage(message: failure.message, shakeTrigger: _shake),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
