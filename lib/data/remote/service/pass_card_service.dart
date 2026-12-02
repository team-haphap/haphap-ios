import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/passcard/pass_card_dto.dart';

/// Android `PassCardService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class PassCardService {
  const PassCardService(this._dio);

  final Dio _dio;

  Future<BaseResponse<PassCardStorageResponseDto>> getPassCardStorage({
    required int page,
    required int size,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/pass-cards',
      queryParameters: {'page': page, 'size': size},
    );
    return BaseResponse.fromJson(
      response.data!,
      PassCardStorageResponseDto.fromJson,
    );
  }

  Future<BaseResponse<PassCardDetailResponseDto>> getPassCardDetail(
    int registrationId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/pass-cards/$registrationId',
    );
    return BaseResponse.fromJson(
      response.data!,
      PassCardDetailResponseDto.fromJson,
    );
  }

  Future<BaseResponse<List<PassCardUnconfirmedItemDto>>>
  getUnconfirmedPassCards() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/pass-cards/unconfirmed',
    );
    return BaseResponse.fromJson(
      response.data!,
      PassCardUnconfirmedItemDto.listFromJson,
    );
  }

  /// 본문 없이 204.
  Future<void> patchPassCardConfirm(int registrationId) async {
    await _dio.patch<void>('/api/v1/pass-cards/$registrationId/confirm');
  }
}
