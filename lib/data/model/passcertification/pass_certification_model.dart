/// Android `PassCertificationModel.kt`에 대응. 반려 목록 항목.
class PassCertificationModel {
  const PassCertificationModel({
    required this.id,
    required this.imageUrl,
    required this.companyName,
    required this.stageName,
    required this.title,
  });

  /// registrationId.
  final int id;
  final String imageUrl;
  final String companyName;
  final String stageName;
  final String title;
}

/// Android `PassCertificationDetailModel.kt`에 대응.
class PassCertificationDetailModel {
  const PassCertificationDetailModel({
    this.companyName = '',
    this.title = '',
    this.stageName = '',
    this.submittedDate = '',
    this.rejectReason = '',
    this.imageUrls = const [],
    this.isResubmittable = true,
    this.status = 'REJECTED',
  });

  final String companyName;
  final String title;
  final String stageName;

  /// "yyyy.MM.dd." 형식.
  final String submittedDate;
  final String rejectReason;
  final List<String> imageUrls;

  /// 반려 상태이고 재제출 기한이 남았을 때만 true.
  final bool isResubmittable;
  final String status;
}
