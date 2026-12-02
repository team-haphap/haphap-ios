import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/util/result.dart';
import '../../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../../data/model/passcertification/pass_certification_model.dart';
import '../../mypage/mypage_riverpod.dart';
import '../../register/model/register_proof_image_model.dart';
import '../../register/register_riverpod.dart';
import '../../register/type/register_proof_image_error_type.dart';

const resubmitFailedMessage = '제출이 실패했어요. 다시 시도해주세요.';

/// Android `PassCertificationDetailContract.State`에 대응.
class PassCertificationDetailState {
  const PassCertificationDetailState({
    this.certification = const PassCertificationDetailModel(),
    this.isLoaded = false,
    this.isError = false,
    this.isResubmitMode = false,
    this.newImages = const [],
    this.isSubmitting = false,
    this.isSubmitted = false,
  });

  final PassCertificationDetailModel certification;
  final bool isLoaded;
  final bool isError;
  final bool isResubmitMode;

  /// 새로 고른 이미지(실패한 것 포함 최대 3장).
  final List<RegisterProofImageModel> newImages;
  final bool isSubmitting;

  /// 제출 성공 — 화면이 완료 화면으로 넘어간다.
  final bool isSubmitted;

  int get remainingImageCount => maxProofImageCount - newImages.length;

  /// 화면설계서: n은 정상 이미지만 센다.
  int get validImageCount => newImages.where((e) => e.isValid).length;

  /// 정상 이미지가 1장 이상이고 모두 업로드가 끝났을 때.
  bool get isResubmitEnabled {
    final valid = newImages.where((e) => e.isValid);
    return valid.isNotEmpty &&
        valid.every((e) => e.isUploaded) &&
        !isSubmitting;
  }

  PassCertificationDetailState copyWith({
    PassCertificationDetailModel? certification,
    bool? isLoaded,
    bool? isError,
    bool? isResubmitMode,
    List<RegisterProofImageModel>? newImages,
    bool? isSubmitting,
    bool? isSubmitted,
  }) {
    return PassCertificationDetailState(
      certification: certification ?? this.certification,
      isLoaded: isLoaded ?? this.isLoaded,
      isError: isError ?? this.isError,
      isResubmitMode: isResubmitMode ?? this.isResubmitMode,
      newImages: newImages ?? this.newImages,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }
}

/// Android `PassCertificationDetailViewModel.kt`에 대응. 반려 내용 확인 →
/// [인증자료 제출하기] → 새 이미지 첨부 → [다시 제출하기].
class PassCertificationDetailNotifier
    extends AutoDisposeFamilyNotifier<PassCertificationDetailState, int> {
  var _disposed = false;

  /// 경로별 업로드 세대 — 지웠거나 다시 올린 항목의 옛 응답은 버린다.
  final _uploadGeneration = <String, int>{};
  var _generationSeq = 0;

  @override
  PassCertificationDetailState build(int arg) {
    ref.onDispose(() => _disposed = true);
    Future.microtask(_getDetail);
    return const PassCertificationDetailState();
  }

  Future<void> _getDetail() async {
    final result = await ref
        .read(passCertificationRepositoryProvider)
        .getCertificationDetail(arg);
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(certification: value, isLoaded: true);
      case Err():
        state = state.copyWith(isLoaded: true, isError: true);
    }
  }

  bool get canStartResubmit =>
      state.isLoaded && !state.isError && state.certification.isResubmittable;

  void onSubmitClick() {
    if (!canStartResubmit) return;
    state = state.copyWith(isResubmitMode: true);
  }

  void onImagesPicked(List<PickedProofImage> picked) {
    if (state.isSubmitting) return;
    final existing = state.newImages.map((e) => e.path).toSet();
    final accepted = picked
        .where((p) => existing.add(p.path))
        .take(state.remainingImageCount)
        .map(toProofImage)
        .toList();
    if (accepted.isEmpty) return;
    state = state.copyWith(newImages: [...state.newImages, ...accepted]);
    for (final image in accepted.where((e) => e.isValid)) {
      _upload(image);
    }
  }

  Future<void> _upload(RegisterProofImageModel image) async {
    final generation = ++_generationSeq;
    _uploadGeneration[image.path] = generation;
    final result = await ref
        .read(registerRepositoryProvider)
        .postVerificationImage(image.path, image.fileName);
    if (_disposed || _uploadGeneration[image.path] != generation) return;
    switch (result) {
      case Ok(:final value):
        _updateImage(image.path, (e) => e.copyWith(imageId: value));
      case Err(:final error):
        final type = error is DioException && error.response?.statusCode == 413
            ? RegisterProofImageErrorType.sizeExceeded
            : RegisterProofImageErrorType.loadFailed;
        _updateImage(image.path, (e) => e.copyWith(error: type));
    }
  }

  void onDeleteImageClick(String path) {
    if (state.isSubmitting) return;
    _uploadGeneration.remove(path);
    state = state.copyWith(
      newImages: state.newImages.where((e) => e.path != path).toList(),
    );
  }

  Future<void> onResubmitClick() async {
    if (!state.isResubmitEnabled) return;
    final imageIds = state.newImages
        .where((e) => e.isUploaded)
        .map((e) => e.imageId!)
        .toList();

    state = state.copyWith(isSubmitting: true);
    final result = await ref
        .read(passCertificationRepositoryProvider)
        .putVerificationImages(arg, imageIds);
    if (_disposed) return;

    switch (result) {
      case Ok():
        state = state.copyWith(isSubmitting: false, isSubmitted: true);
      case Err(:final error):
        state = state.copyWith(isSubmitting: false);
        if (_imageErrorCodes.contains(_errorCode(error))) {
          // 서버가 이미지 id를 못 쓴다고 하면 같은 id로는 계속 실패하니
          // 다시 올려 새 id를 받는다.
          final reuploads = state.newImages.where((e) => e.isUploaded).toList();
          state = state.copyWith(
            newImages: [
              for (final image in state.newImages)
                image.isUploaded ? image.copyWith(clearImageId: true) : image,
            ],
          );
          for (final image in reuploads) {
            _upload(image);
          }
        }
        showHapHapToast(
          const HapHapToastVisuals(
            message: resubmitFailedMessage,
            isAlarm: false,
          ),
        );
    }
  }

  void _updateImage(
    String path,
    RegisterProofImageModel Function(RegisterProofImageModel) transform,
  ) {
    state = state.copyWith(
      newImages: [
        for (final image in state.newImages)
          image.path == path ? transform(image) : image,
      ],
    );
  }
}

const _imageErrorCodes = {
  'IMAGE_NOT_FOUND',
  'IMAGE_NOT_OWNED',
  'IMAGE_ALREADY_ATTACHED',
};

String? _errorCode(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is Map && data['code'] is String) return data['code'] as String;
  return null;
}

final passCertificationDetailProvider = NotifierProvider.autoDispose
    .family<PassCertificationDetailNotifier, PassCertificationDetailState, int>(
      PassCertificationDetailNotifier.new,
    );
