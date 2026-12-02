import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../local/datasource/api/local_token_data_source.dart';
import '../../../mapper/mypage/mypage_mapper.dart';
import '../../../model/mypage/mypage_model.dart';
import '../../../remote/datasource/api/mypage/mypage_data_source.dart';
import '../../../remote/dto/mypage/leave_request_dto.dart';
import '../../../remote/dto/mypage/logout_request_dto.dart';
import '../../api/mypage/mypage_repository.dart';

const _httpUnauthorized = 401;
const _httpNotFound = 404;

class MyPageRepositoryImpl implements MyPageRepository {
  const MyPageRepositoryImpl(
    this._dataSource,
    this._localTokenDataSource,
    this._getDeviceId,
  );

  final MyPageDataSource _dataSource;
  final LocalTokenDataSource _localTokenDataSource;

  /// Android `FirebaseMessagingManager.getInstallationId()`에 대응.
  final Future<String?> Function() _getDeviceId;

  @override
  Future<Result<MyPageModel>> getMyPage() {
    return runCatchingAsync(() async {
      final response = await _dataSource.getMyPage();
      final dto = response.checkData();
      return dto.toModel();
    });
  }

  @override
  Future<Result<void>> deleteMember(String reason, String? etcReason) {
    return runCatchingAsync(() async {
      try {
        await _dataSource.deleteMember(
          LeaveRequestDto(reason: reason, etcReason: etcReason),
        );
      } on DioException catch (e) {
        // 이미 탈퇴된 회원(404)은 성공으로 본다.
        if (e.response?.statusCode != _httpNotFound) {
          rethrow;
        }
      }

      await _localTokenDataSource.clearTokens();
    });
  }

  @override
  Future<Result<void>> postLogout() {
    return runCatchingAsync(() async {
      final accessToken = await _localTokenDataSource.getAccessToken();

      if (accessToken != null && accessToken.isNotEmpty) {
        String? deviceId;
        try {
          deviceId = await _getDeviceId();
        } catch (_) {
          // 서버 명세에서 deviceId는 선택값이다. 기기 ID 실패로 세션 폐기를 건너뛰지 않는다.
          debugPrint('Installation id unavailable for logout');
        }
        try {
          await _dataSource.postLogout(LogoutRequestDto(deviceId: deviceId));
        } on DioException catch (e) {
          if (e.response?.statusCode != _httpUnauthorized) rethrow;
        }
      }

      await _localTokenDataSource.clearTokens();
    });
  }
}
