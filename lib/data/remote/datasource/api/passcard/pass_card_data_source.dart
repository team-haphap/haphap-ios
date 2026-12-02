import '../../../dto/base_response.dart';
import '../../../dto/passcard/pass_card_dto.dart';

abstract class PassCardDataSource {
  Future<BaseResponse<PassCardStorageResponseDto>> getPassCardStorage({
    required int page,
    required int size,
  });

  Future<BaseResponse<PassCardDetailResponseDto>> getPassCardDetail(
    int registrationId,
  );

  Future<BaseResponse<List<PassCardUnconfirmedItemDto>>>
  getUnconfirmedPassCards();

  Future<void> patchPassCardConfirm(int registrationId);
}
