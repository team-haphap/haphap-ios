import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/local/datasource/api/local_token_data_source.dart';
import '../../data/local/datasource/impl/local_token_data_source_impl.dart';
import 'auth_interceptor.dart';
import 'session_expired_notifier.dart';
import 'token_authenticator.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(),
);

final localTokenDataSourceProvider = Provider<LocalTokenDataSource>(
  (ref) => LocalTokenDataSourceImpl(ref.read(secureStorageProvider)),
);

/// Base URL comes from `API_BASE_URL` in `.env` — never hardcoded here, so
/// switching between local/staging/prod only touches `.env`.
BaseOptions _baseOptions() {
  final baseUrl = dotenv.env['API_BASE_URL'];
  if (baseUrl == null || baseUrl.isEmpty) {
    throw StateError('.env에 API_BASE_URL이 설정되어 있지 않아요.');
  }

  return BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    contentType: 'application/json',
  );
}

/// Android의 HttpLoggingInterceptor(BODY 레벨, 디버그 전용)에 대응.
/// `redactHeader("Authorization")`처럼 토큰이 로그에 찍히지 않도록 요청
/// 헤더는 출력하지 않는다.
void _addLogging(Dio dio) {
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
      ),
    );
  }
}

final dioProvider = Provider<Dio>((ref) {
  final tokenDataSource = ref.read(localTokenDataSourceProvider);

  // 토큰 재발급/재시도 전용 — TokenAuthenticator가 없는 Dio.
  final plainDio = Dio(_baseOptions());
  _addLogging(plainDio);

  final dio = Dio(_baseOptions());
  dio.interceptors.addAll([
    AuthInterceptor(tokenDataSource),
    TokenAuthenticator(tokenDataSource, plainDio, sessionExpiredNotifier),
  ]);
  _addLogging(dio);

  return dio;
});
