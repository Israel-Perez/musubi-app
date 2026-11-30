import 'package:dio/dio.dart';
import 'package:musubi_app/core/errors/api_failure.dart';
import 'package:musubi_app/core/network/api_paths.dart';
import 'package:musubi_app/core/session/session_tokens.dart';
import 'package:musubi_app/features/auth/domain/account_repository.dart';

/// [AccountRepository] sobre `/api/v1/account` (con `two-step`, SCRUM-131) y
/// `/api/v1/auth/password/change` (filas M-01 de
/// `musubi-api/docs/endpoints.md`). Usa el cliente con sesion.
class HttpAccountRepository implements AccountRepository {
  new(this._dio);

  final Dio _dio;

  @override
  Future<void> deleteAccount(String password) async {
    try {
      await _dio.post<void>(
        ApiPaths.accountDelete,
        data: {'password': password},
      );
    } on DioException catch (error) {
      // Se traduce (no se traga): la pantalla decide por el code.
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<SessionTokens> changePassword({
    required String current,
    required String next,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiPaths.authPasswordChange,
        data: {'currentPassword': current, 'newPassword': next},
      );
      return SessionTokens.fromApi(response.data!);
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<bool> twoStepEnabled() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiPaths.accountTwoStep,
      );
      return response.data?['enabled'] == true;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<bool> setTwoStep({
    required bool enabled,
    required String password,
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        ApiPaths.accountTwoStep,
        data: {'enabled': enabled, 'password': password},
      );
      return response.data?['enabled'] == true;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }
}
