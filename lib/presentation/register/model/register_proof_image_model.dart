import '../type/register_proof_image_error_type.dart';

/// 합격 인증 이미지는 최대 3장.
const maxProofImageCount = 3;

/// 장당 10MB(정확히 10MB는 허용).
const maxProofImageBytes = 10 * 1024 * 1024;

/// 첨부 가이드의 JPG, JPEG, PNG, HEIC.
const supportedProofImageExtensions = {'jpg', 'jpeg', 'png', 'heic', 'heif'};

/// 사진 선택기에서 고른 파일 한 장(화면 → 노티파이어로 넘기는 값).
class PickedProofImage {
  const PickedProofImage({
    required this.path,
    required this.name,
    this.sizeBytes,
  });

  final String path;
  final String name;

  /// 파일 크기를 읽지 못하면 null(→ 불러오기 실패).
  final int? sizeBytes;
}

/// Android `RegisterProofImageModel.kt`에 대응.
class RegisterProofImageModel {
  const RegisterProofImageModel({
    required this.path,
    required this.fileName,
    required this.sizeText,
    this.error,
    this.imageId,
  });

  /// 기기 안 파일 경로(썸네일·업로드·중복 판별에 쓴다).
  final String path;
  final String fileName;
  final String sizeText;
  final RegisterProofImageErrorType? error;

  /// 서버 업로드가 끝나 받은 id. 업로드 중이면 null.
  final int? imageId;

  /// 형식·용량 검사를 통과한(실패가 아닌) 이미지. 업로드 중인 것도 포함.
  bool get isValid => error == null;

  /// 업로드까지 끝나 등록에 쓸 수 있는 이미지.
  bool get isUploaded => error == null && imageId != null;

  RegisterProofImageModel copyWith({
    RegisterProofImageErrorType? error,
    int? imageId,
    bool clearImageId = false,
  }) {
    return RegisterProofImageModel(
      path: path,
      fileName: fileName,
      sizeText: sizeText,
      error: error ?? this.error,
      imageId: clearImageId ? null : (imageId ?? this.imageId),
    );
  }
}

String proofImageSizeText(int bytes) {
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)}KB';
  return '${(kb / 1024).toStringAsFixed(1)}MB';
}

String _extensionOf(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
}

/// 고른 파일을 형식·용량 기준으로 검사해 목록 항목으로 만든다.
RegisterProofImageModel toProofImage(PickedProofImage picked) {
  final size = picked.sizeBytes;
  final RegisterProofImageErrorType? error;
  if (size == null || size <= 0) {
    error = RegisterProofImageErrorType.loadFailed;
  } else if (!supportedProofImageExtensions.contains(
    _extensionOf(picked.name),
  )) {
    error = RegisterProofImageErrorType.unsupportedFormat;
  } else if (size > maxProofImageBytes) {
    error = RegisterProofImageErrorType.sizeExceeded;
  } else {
    error = null;
  }
  return RegisterProofImageModel(
    path: picked.path,
    fileName: picked.name,
    sizeText: size == null ? '' : proofImageSizeText(size),
    error: error,
  );
}
