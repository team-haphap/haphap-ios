import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../local/datasource/api/local_token_data_source.dart';
import '../../../mapper/mypage/mypage_mapper.dart';
import '../../../mapper/mypage/mypage_summary_mapper.dart';
import '../../../model/myapplication/my_application_model.dart';
import '../../../model/mypage/mypage_model.dart';
import '../../../model/mypage/mypage_summary_model.dart';
import '../../../remote/datasource/api/mypage/mypage_data_source.dart';
import '../../../remote/dto/mypage/leave_request_dto.dart';
import '../../../remote/dto/mypage/logout_request_dto.dart';
import '../../api/mypage/mypage_repository.dart';

const _httpUnauthorized = 401;
const _httpNotFound = 404;
const _httpBadRequest = 400;
const _httpConflict = 409;
const _reachabilityTimeout = Duration(seconds: 5);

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
        if (e.response?.statusCode != _httpNotFound) rethrow;
      }

      await _localTokenDataSource.clearTokens();
    });
  }

  @override
  Future<Result<void>> postLogout() {
    return runCatchingAsync(() async {
      final accessToken = await _localTokenDataSource.getAccessToken();

      if (accessToken != null && accessToken.isNotEmpty) {
        final deviceId = await _getDeviceId();

        if (deviceId != null) {
          try {
            await _dataSource.postLogout(LogoutRequestDto(deviceId: deviceId));
          } on DioException catch (e) {
            // 이미 만료된 세션(401)은 성공으로 본다.
            if (e.response?.statusCode != _httpUnauthorized) rethrow;
          }
        } else {
          debugPrint('Installation id is null. Skip remote logout');
          // 서버 요청을 건너뛰면 네트워크가 끊겨 있어도 로그아웃이 "성공"해
          // 버린다(정책 1-5: 네트워크 불가 시 로그인 상태 유지). 서버에 닿을 수
          // 있는지만 확인하고, 안 되면 실패로 돌려 토스트를 띄운다.
          await _ensureServerReachable();
        }
      }

      await _localTokenDataSource.clearTokens();
    });
  }

  @override
  Future<Result<MyPageSummaryModel>> getMyPageSummary() =>
      runCatchingAsync(() async {
        final response = await _dataSource.getMyPageSummary();
        return response.checkData().toModel();
      });

  @override
  Future<Result<List<MyRecentApplicationModel>>> getMyRegistrationsPreview() =>
      runCatchingAsync(() async {
        final response = await _dataSource.getMyRegistrationsPreview();
        return response.checkData().map((dto) => dto.toModel()).toList();
      });

  @override
  Future<Result<MyApplicationListModel>> getMyApplicationList(
    MyApplicationFilter filter,
  ) => runCatchingAsync(() async {
    final response = await _dataSource.getMyApplicationList(filter.filterValue);
    return response.checkData().toModel();
  });

  @override
  Future<Result<MyPageProfileModel>> getProfile() => runCatchingAsync(() async {
    final response = await _dataSource.getMyPage();
    final dto = response.checkData();
    return MyPageProfileModel(
      nickname: removeAnonymousPrefix(dto.anonymousName),
      profileImageUrl: dto.profileImageUrl,
    );
  });

  @override
  Future<Result<NicknameValidationResult>> getNicknameValidation(
    String nickname,
  ) => runCatchingAsync(() async {
    try {
      await _dataSource.getNicknameValidation(nickname);
      return NicknameValidationResult.available;
    } on DioException catch (e) {
      return switch (e.response?.statusCode) {
        _httpConflict => NicknameValidationResult.duplicated,
        _httpBadRequest => NicknameValidationResult.invalid,
        _ => throw e,
      };
    }
  });

  @override
  Future<Result<MyPageProfileModel>> patchProfile({
    String? nickname,
    String? imagePath,
    String? imageFileName,
  }) => runCatchingAsync(() async {
    final response = await _dataSource.patchProfile(
      nickname: nickname,
      imagePath: imagePath,
      imageFileName: imageFileName,
    );
    final dto = response.checkData();
    return MyPageProfileModel(
      nickname: dto.nickname,
      profileImageUrl: dto.profileImageUrl ?? '',
    );
  });

  /// DNS 조회는 OS 캐시로 오프라인에서도 성공할 수 있어서, 실제로 서버에
  /// 소켓을 열어 본다. 연결이 안 되면 [SocketException]이 그대로 올라간다.
  Future<void> _ensureServerReachable() async {
    final uri = Uri.tryParse(dotenv.env['API_BASE_URL'] ?? '');
    if (uri == null || uri.host.isEmpty) return;
    final socket = await Socket.connect(
      uri.host,
      uri.port,
      timeout: _reachabilityTimeout,
    );
    socket.destroy();
  }
}
