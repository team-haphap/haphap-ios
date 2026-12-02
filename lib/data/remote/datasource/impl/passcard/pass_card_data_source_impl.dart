import '../../../dto/base_response.dart';
import '../../../dto/passcard/pass_card_dto.dart';
import '../../../service/pass_card_service.dart';
import '../../api/passcard/pass_card_data_source.dart';

class PassCardDataSourceImpl implements PassCardDataSource {
  const PassCardDataSourceImpl(this._service);

  final PassCardService _service;

  @override
  Future<BaseResponse<PassCardStorageResponseDto>> getPassCardStorage({
    required int page,
    required int size,
  }) => _service.getPassCardStorage(page: page, size: size);

  @override
  Future<BaseResponse<PassCardDetailResponseDto>> getPassCardDetail(
    int registrationId,
  ) => _service.getPassCardDetail(registrationId);

  @override
  Future<BaseResponse<List<PassCardUnconfirmedItemDto>>>
  getUnconfirmedPassCards() => _service.getUnconfirmedPassCards();

  @override
  Future<void> patchPassCardConfirm(int registrationId) =>
      _service.patchPassCardConfirm(registrationId);
}
