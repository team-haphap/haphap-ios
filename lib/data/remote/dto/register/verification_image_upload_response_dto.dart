/// Android `VerificationImageUploadResponseDto.kt`에 대응.
class VerificationImageUploadResponseDto {
  const VerificationImageUploadResponseDto({required this.imageIds});

  factory VerificationImageUploadResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    final raw = json['imageIds'];
    return VerificationImageUploadResponseDto(
      imageIds: raw is List
          ? raw.whereType<num>().map((e) => e.toInt()).toList()
          : const [],
    );
  }

  final List<int> imageIds;
}
