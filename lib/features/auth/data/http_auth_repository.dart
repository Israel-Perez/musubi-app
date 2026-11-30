import 'package:dio/dio.dart';
import 'package:musubi_app/core/errors/api_failure.dart';
import 'package:musubi_app/core/network/api_paths.dart';
import 'package:musubi_app/core/session/session_tokens.dart';
import 'package:musubi_app/features/auth/domain/auth_models.dart';
import 'package:musubi_app/features/auth/domain/auth_repository.dart';

/// [AuthRepository] sobre `/api/v1/auth` (filas M-01 de
/// `musubi-api/docs/endpoints.md`). Usa el cliente sin sesion.
class HttpAuthRepository implements AuthRepository {
  new(this._dio);

  final Dio _dio;

  @override
  Future<Campus> resolveCampus(String email) async =>
      _campus(await _post(ApiPaths.authCampus, {'email': email.trim()}));

  @override
  Future<Registration> register({
    required String email,
    required String fullName,
    required String password,
    required bool acceptTerms,
    required bool acceptPrivacy,
  }) async {
    final body = await _post(ApiPaths.authRegister, {
      'email': email.trim(),
      'fullName': fullName.trim(),
      'password': password,
      'acceptTerms': acceptTerms,
      'acceptPrivacy': acceptPrivacy,
    });
    return Registration(
      email: body['email'] as String,
      codeExpiresAt: _date(body['codeExpiresAt']),
      resendAvailableAt: _date(body['resendAvailableAt']),
    );
  }

  @override
  Future<DateTime> resendCode(String email) async => _date(
    (await _post(ApiPaths.authResend, {
      'email': email.trim(),
    }))['resendAvailableAt'],
  );

  @override
  Future<SignedInSession> confirmCode({
    required String email,
    required String code,
  }) async => _session(
    await _post(ApiPaths.authConfirm, {
      'email': email.trim(),
      'code': code.trim(),
    }),
  );

  @override
  Future<SignedInSession> signIn({
    required String email,
    required String password,
  }) async {
    final body = await _post(ApiPaths.authLogin, {
      'email': email.trim(),
      'password': password,
    });
    // `202 TwoStepChallengeResponse` (SCRUM-131): falta el codigo del correo.
    if (body['twoStepRequired'] == true) {
      throw TwoStepRequired(
        email: body['email'] as String,
        resendAvailableAt: _date(body['resendAvailableAt']),
      );
    }
    return _session(body);
  }

  @override
  Future<SignedInSession> confirmTwoStep({
    required String email,
    required String code,
  }) async => _session(
    await _post(ApiPaths.authLoginTwoStep, {
      'email': email.trim(),
      'code': code.trim(),
    }),
  );

  @override
  Future<DateTime> requestPasswordReset(String email) async => _date(
    (await _post(ApiPaths.authPasswordForgot, {
      'email': email.trim(),
    }))['resendAvailableAt'],
  );

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _post(ApiPaths.authPasswordReset, {
    'email': email.trim(),
    'code': code.trim(),
    'newPassword': newPassword,
  }, expectBody: false);

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object> body, {
    bool expectBody = true,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      final data = response.data;
      if (!expectBody) return const {};
      if (data == null) {
        throw const ApiFailure(
          code: ApiFailure.serverError,
          message: 'El servidor respondió algo inesperado.',
        );
      }
      return data;
    } on DioException catch (error) {
      // Se traduce (no se traga): la pantalla decide por el code.
      throw ApiFailure.fromDio(error);
    }
  }

  /// `SessionResponse` (fixture `session.json` del back).
  static SignedInSession _session(Map<String, dynamic> body) {
    final user = body['user'] as Map<String, dynamic>;
    return SignedInSession(
      tokens: SessionTokens.fromApi(body),
      user: AuthUser(
        id: user['id'] as String,
        fullName: user['fullName'] as String,
        email: user['email'] as String,
        emailVerified: user['emailVerified'] as bool,
        campus: _campus(user['campus'] as Map<String, dynamic>),
      ),
    );
  }

  static Campus _campus(Map<String, dynamic> json) => Campus(
    shortName: json['shortName'] as String,
    name: json['name'] as String,
  );

  static DateTime _date(Object? value) => DateTime.parse('$value').toUtc();
}
