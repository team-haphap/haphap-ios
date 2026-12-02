import '../../../../core/util/result.dart';
import '../../../model/passcard/pass_card_model.dart';

abstract class PassCardRepository {
  /// 보관함 전체 목록 (서버 페이지를 끝까지 이어 받는다).
  Future<Result<List<PassCardStorageModel>>> getPassCardStorage();

  Future<Result<PassCardDetailModel>> getPassCardDetail(int registrationId);

  Future<Result<List<PassCardUnconfirmedModel>>> getUnconfirmedPassCards();

  Future<Result<void>> patchPassCardConfirm(int registrationId);
}
