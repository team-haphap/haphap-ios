import '../../../../core/util/result.dart';
import '../../../model/passcertification/pass_certification_model.dart';

abstract class PassCertificationRepository {
  /// 재제출할 수 있는 반려 건 (반려된 시각이 오래된 순).
  Future<Result<List<PassCertificationModel>>> getRejectedCertifications();

  /// 상세 조회 API가 없어 현황 조회 응답에서 해당 건을 찾는다(Android와 동일).
  Future<Result<PassCertificationDetailModel>> getCertificationDetail(
    int registrationId,
  );

  Future<Result<void>> putVerificationImages(
    int registrationId,
    List<int> imageIds,
  );
}
