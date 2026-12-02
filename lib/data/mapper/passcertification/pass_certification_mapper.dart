import '../../../core/extensions/date_time_ext.dart';
import '../../model/passcertification/pass_certification_model.dart';
import '../../remote/dto/passcertification/verification_summary_response_dto.dart';

/// Android `PassCertificationMapper.kt`에 대응.
extension VerificationSummaryResponseDtoMapper
    on VerificationSummaryResponseDto {
  /// 재제출할 수 있는 반려 건만, 반려된 시각이 오래된 순으로.
  List<PassCertificationModel> toRejectedModels() {
    final rejected = items.where((item) => item.resubmittable).toList()
      ..sort((a, b) => (a.resolvedAt ?? '').compareTo(b.resolvedAt ?? ''));
    return rejected.map((item) => item.toModel()).toList();
  }
}

extension VerificationItemResponseDtoMapper on VerificationItemResponseDto {
  PassCertificationModel toModel() => PassCertificationModel(
    id: registrationId,
    imageUrl: companyLogoImageUrl,
    companyName: companyName,
    stageName: stageName,
    title: postingTitle,
  );

  PassCertificationDetailModel toDetailModel() => PassCertificationDetailModel(
    companyName: companyName,
    title: postingTitle,
    stageName: stageName,
    submittedDate: submittedAt?.toDotDate(trailingDot: true) ?? '',
    rejectReason: rejectReason ?? '',
    imageUrls: submittedImageUrls,
    isResubmittable: status == 'REJECTED' && resubmittable,
    status: status,
  );
}
