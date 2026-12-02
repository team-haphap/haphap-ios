import '../../../dto/base_response.dart';
import '../../../dto/passcertification/verification_summary_response_dto.dart';

abstract class PassCertificationDataSource {
  Future<BaseResponse<VerificationSummaryResponseDto>> getVerificationSummary();

  Future<BaseResponse<void>> putVerificationImages(
    int registrationId,
    List<int> imageIds,
  );
}
