import '../json_read.dart';

/// `GET /api/v1/members/me/verifications/summary` 응답.
/// Android `VerificationSummaryResponseDto.kt`에 대응.
class VerificationSummaryResponseDto {
  const VerificationSummaryResponseDto({required this.items});

  factory VerificationSummaryResponseDto.fromJson(Map<String, dynamic> json) {
    return VerificationSummaryResponseDto(
      items: readObjectList(
        json['items'],
      ).map(VerificationItemResponseDto.fromJson).toList(),
    );
  }

  final List<VerificationItemResponseDto> items;
}

class VerificationItemResponseDto {
  const VerificationItemResponseDto({
    required this.registrationId,
    required this.companyName,
    required this.companyLogoImageUrl,
    required this.postingTitle,
    required this.stageName,
    required this.status,
    required this.submittedAt,
    required this.resolvedAt,
    required this.resubmittable,
    required this.submittedImageUrls,
    required this.rejectReason,
  });

  factory VerificationItemResponseDto.fromJson(Map<String, dynamic> json) {
    return VerificationItemResponseDto(
      registrationId: readInt(json['registrationId']),
      companyName: readString(json['companyName']),
      companyLogoImageUrl: readString(json['companyLogoImageUrl']),
      postingTitle: readString(json['postingTitle']),
      stageName: readString(json['stageName']),
      status: readString(json['status']),
      submittedAt: readNullableString(json['submittedAt']),
      resolvedAt: readNullableString(json['resolvedAt']),
      resubmittable: readBool(json['resubmittable']),
      submittedImageUrls: readStringList(json['submittedImageUrls']),
      rejectReason: readNullableString(json['rejectReason']),
    );
  }

  final int registrationId;
  final String companyName;
  final String companyLogoImageUrl;
  final String postingTitle;
  final String stageName;
  final String status;
  final String? submittedAt;
  final String? resolvedAt;
  final bool resubmittable;
  final List<String> submittedImageUrls;
  final String? rejectReason;
}
