import '../../../dto/base_response.dart';
import '../../../dto/passcertification/verification_summary_response_dto.dart';
import '../../../service/pass_certification_service.dart';
import '../../api/passcertification/pass_certification_data_source.dart';

class PassCertificationDataSourceImpl implements PassCertificationDataSource {
  const PassCertificationDataSourceImpl(this._service);

  final PassCertificationService _service;

  @override
  Future<BaseResponse<VerificationSummaryResponseDto>>
  getVerificationSummary() => _service.getVerificationSummary();

  @override
  Future<BaseResponse<void>> putVerificationImages(
    int registrationId,
    List<int> imageIds,
  ) => _service.putVerificationImages(registrationId, imageIds);
}
