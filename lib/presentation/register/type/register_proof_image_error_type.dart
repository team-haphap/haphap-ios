/// Android `RegisterProofImageErrorType.kt`에 대응. 합격 인증 이미지 한 장의
/// 실패 사유(목록에 빨간 글씨로 보인다).
enum RegisterProofImageErrorType {
  loadFailed('이미지를 불러오는데 실패했어요.'),
  unsupportedFormat('지원하지 않는 형식이에요.'),
  sizeExceeded('용량이 커서 업로드할 수 없어요.');

  const RegisterProofImageErrorType(this.message);

  final String message;
}
