import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../data/model/register/register_dropdown_item_model.dart';
import '../../data/model/register/register_model.dart';
import '../../data/model/register/register_process_model.dart';
import '../../data/model/register/registration_check_type.dart';
import '../../data/model/register/registration_model.dart';
import 'model/register_proof_image_model.dart';
import 'register_riverpod.dart';
import 'register_side_effect.dart';
import 'register_ui_state.dart';
import 'type/notification_channel_type.dart';
import 'type/pass_result_status_button.dart';
import 'type/register_proof_image_error_type.dart';
import 'type/register_step.dart';

const _errorToastMessage = '일시적인 오류가 발생했어요. 잠시 후 다시 시도해주세요.';
const _imageLimitToastMessage = '첨부 가능한 이미지 개수를 초과했어요.';

/// Android `RegisterContract.State`에 대응.
class RegisterState {
  const RegisterState({
    this.step = RegisterStep.selectProcess,
    this.registerInfo = const RegisterModel(),
    this.announceList = const [],
    this.selectedAnnounce,
    this.announceListUiState = const RegisterUiStateIdle(),
    this.processList = const [],
    this.processListUiState = const RegisterUiStateIdle(),
    this.selectedResult,
    this.isChangeModalVisible = false,
    this.proofImages = const [],
    this.confirmedProofImages = const [],
    this.registerUiState = const RegisterUiStateIdle(),
    this.registrationResult,
    this.sideEffect,
  });

  final RegisterStep step;
  final RegisterModel registerInfo;

  final List<RegisterDropDownItemModel> announceList;
  final RegisterDropDownItemModel? selectedAnnounce;
  final RegisterUiState announceListUiState;
  final List<RegisterProcessModel> processList;
  final RegisterUiState processListUiState;

  final PassResultStatusButton? selectedResult;
  final bool isChangeModalVisible;

  /// 합격 인증 이미지 목록(실패 항목 포함, 최대 3개).
  final List<RegisterProofImageModel> proofImages;

  /// STEP 4 → 5로 넘어갈 때 고정한 업로드 완료 이미지(미리보기·등록 요청용).
  /// 확인 화면에 있는 동안 늦게 끝난 업로드가 내용을 바꾸지 않게 한다.
  final List<RegisterProofImageModel> confirmedProofImages;

  final RegisterUiState registerUiState;
  final RegistrationModel? registrationResult;

  /// 한 번 소비되면 지워지는 내비게이션 이벤트. [RegisterSideEffect] 참고.
  final RegisterSideEffect? sideEffect;

  /// 업로드까지 끝난 정상 이미지.
  List<RegisterProofImageModel> get uploadedProofImages =>
      proofImages.where((e) => e.isUploaded).toList();

  int get uploadedProofImageCount => uploadedProofImages.length;

  /// 제목 (n/3)의 n — Android와 같이 실패가 아닌 이미지(업로드 중 포함)를
  /// 센다. STEP 5에서 돌아와도 같은 기준.
  int get validProofImageCount => proofImages.where((e) => e.isValid).length;

  /// 목록은 정상·실패를 합쳐 3개까지 — 3개면 정상이 적어도 더 못 넣는다.
  int get remainingProofImageCount => maxProofImageCount - proofImages.length;

  bool get isContactDateTimeValid => isContactDateTimeNotFuture(
    registerInfo.contactedDate,
    registerInfo.contactedTime,
  );

  bool get isButtonEnabled => switch (step) {
    RegisterStep.selectProcess =>
      selectedAnnounce != null && registerInfo.stageId != null,
    RegisterStep.result => selectedResult != null,
    RegisterStep.contact =>
      isContactDateTimeValid && registerInfo.contactedMethod.isNotEmpty,
    // 정상 첨부(업로드 완료) 이미지가 1장 이상이면 바로 활성.
    RegisterStep.passProof => uploadedProofImageCount > 0,
    RegisterStep.confirm =>
      registerInfo.anonymous && registerUiState is! RegisterUiStateLoading,
    RegisterStep.complete => true,
  };

  RegisterState copyWith({
    RegisterStep? step,
    RegisterModel? registerInfo,
    List<RegisterDropDownItemModel>? announceList,
    RegisterDropDownItemModel? selectedAnnounce,
    RegisterUiState? announceListUiState,
    List<RegisterProcessModel>? processList,
    RegisterUiState? processListUiState,
    PassResultStatusButton? selectedResult,
    bool clearSelectedResult = false,
    bool? isChangeModalVisible,
    List<RegisterProofImageModel>? proofImages,
    List<RegisterProofImageModel>? confirmedProofImages,
    RegisterUiState? registerUiState,
    RegistrationModel? registrationResult,
    RegisterSideEffect? sideEffect,
    bool clearSideEffect = false,
  }) {
    return RegisterState(
      step: step ?? this.step,
      registerInfo: registerInfo ?? this.registerInfo,
      announceList: announceList ?? this.announceList,
      selectedAnnounce: selectedAnnounce ?? this.selectedAnnounce,
      announceListUiState: announceListUiState ?? this.announceListUiState,
      processList: processList ?? this.processList,
      processListUiState: processListUiState ?? this.processListUiState,
      selectedResult: clearSelectedResult
          ? null
          : (selectedResult ?? this.selectedResult),
      isChangeModalVisible: isChangeModalVisible ?? this.isChangeModalVisible,
      proofImages: proofImages ?? this.proofImages,
      confirmedProofImages: confirmedProofImages ?? this.confirmedProofImages,
      registerUiState: registerUiState ?? this.registerUiState,
      registrationResult: registrationResult ?? this.registrationResult,
      sideEffect: clearSideEffect ? null : (sideEffect ?? this.sideEffect),
    );
  }
}

/// 연락받은 날짜·시간이 모두 있고 지금보다 뒤가 아닌지.
bool isContactDateTimeNotFuture(String? dateString, String? timeString) {
  if (dateString == null || timeString == null) return false;
  final date = DateTime.tryParse(dateString);
  final timeParts = timeString.split(':');
  if (date == null || timeParts.length < 2) return false;
  final hour = int.tryParse(timeParts[0]);
  final minute = int.tryParse(timeParts[1]);
  if (hour == null || minute == null) return false;
  final combined = DateTime(date.year, date.month, date.day, hour, minute);
  return !combined.isAfter(DateTime.now());
}

/// Android `RegisterViewModel.kt`에 대응.
///
/// Android는 `Register(jobId)` route 인자로 받아 목록 로딩 후 자동
/// 선택한다. Flutter는 라우팅 대신 family provider의 인자로 jobId를 받는다
/// (JobDetail의 "등록하기"에서 넘어올 땐 실제 postingId, 하단 탭을 직접
/// 눌러 들어올 땐 null — [NavigationPage] 참고).
class RegisterNotifier extends AutoDisposeFamilyNotifier<RegisterState, int?> {
  int? get _jobId => arg;

  bool _disposed = false;

  /// 지금 기다리는 결과 확인 요청의 번호(없으면 null).
  int? _inFlightCheckToken;

  /// 결과 확인 요청이 보낸 뒤에도 유효한지 판별하는 번호. 뒤로 가기·선택
  /// 변경마다 올려서, 같은 값으로 돌아왔어도 이전 응답은 버린다.
  int _checkToken = 0;

  @override
  RegisterState build(int? arg) {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(_loadAnnounceList);
    return const RegisterState();
  }

  void _toast(String message, {bool isAlarm = false}) {
    showHapHapToast(HapHapToastVisuals(message: message, isAlarm: isAlarm));
  }

  // ---------------------------------------------------------------------------
  // 공통 이동

  void onNextClick() {
    if (!state.isButtonEnabled) return;
    switch (state.step) {
      case RegisterStep.selectProcess:
      case RegisterStep.contact:
      case RegisterStep.passProof:
        _moveToNextStep(from: state.step);
      case RegisterStep.result:
        _checkRegistration();
      case RegisterStep.confirm:
        _register();
      case RegisterStep.complete:
        onFinishClick();
    }
  }

  /// 상단 뒤로 가기. 첫 단계면 false를 돌려 화면이 닫히게 한다.
  bool onBackClick() {
    if (state.registerUiState is RegisterUiStateLoading) return true;
    if (state.registerUiState is RegisterUiStateSubmissionFailure) {
      state = state.copyWith(registerUiState: const RegisterUiStateIdle());
      return true;
    }
    // 등록이 끝난 뒤에는 확인 화면으로 돌아가지 않고 완료와 똑같이 나간다.
    if (state.step == RegisterStep.complete) {
      onFinishClick();
      return true;
    }
    _checkToken++;
    final previous = state.step.previous(state.selectedResult);
    if (previous == null) return false;
    state = state.copyWith(step: previous, isChangeModalVisible: false);
    return true;
  }

  void _moveToNextStep({required RegisterStep from}) {
    if (state.step != from) return;
    final next = state.step.next(state.selectedResult);
    if (next == null) return;
    state = state.copyWith(
      step: next,
      confirmedProofImages: next == RegisterStep.confirm
          ? state.uploadedProofImages
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 1: 공고·전형

  Future<void> _loadAnnounceList() async {
    if (_disposed) return;
    state = state.copyWith(announceListUiState: const RegisterUiStateLoading());

    final result = await ref
        .read(registerRepositoryProvider)
        .getRegisterPostNames();
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          announceList: value,
          announceListUiState: const RegisterUiStateSuccess(),
        );
        RegisterDropDownItemModel? matched;
        for (final item in value) {
          if (item.id == _jobId) matched = item;
        }
        if (matched != null) onAnnounceSelected(matched);
      case Err(:final error):
        state = state.copyWith(
          announceListUiState: RegisterUiStateFailure(error.toString()),
        );
    }
  }

  void onAnnounceSelected(RegisterDropDownItemModel item) {
    _checkToken++;
    if (state.selectedAnnounce?.id == item.id &&
        state.processListUiState is RegisterUiStateSuccess) {
      return;
    }
    // 공고가 바뀌면 그 뒤에 입력한 값은 모두 처음부터.
    state = RegisterState(
      announceList: state.announceList,
      announceListUiState: state.announceListUiState,
      selectedAnnounce: item,
      registerInfo: RegisterModel(postingId: item.id),
      processListUiState: const RegisterUiStateLoading(),
    );
    _loadStages(item.id);
  }

  Future<void> _loadStages(int postingId) async {
    final result = await ref
        .read(registerRepositoryProvider)
        .getRegisterPostStages(postingId);
    // 늦게 온 이전 공고의 전형 목록은 버린다.
    if (_disposed || state.selectedAnnounce?.id != postingId) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          processList: value,
          processListUiState: const RegisterUiStateSuccess(),
        );
      case Err(:final error):
        state = state.copyWith(
          processListUiState: RegisterUiStateFailure(error.toString()),
        );
    }
  }

  void onProcessSelected(int id) {
    if (state.registerInfo.stageId == id) return;
    _checkToken++;
    // 전형이 바뀌어도 결과·날짜·이미지 등은 처음부터.
    state = state.copyWith(
      registerInfo: RegisterModel(
        postingId: state.registerInfo.postingId,
        stageId: id,
      ),
      clearSelectedResult: true,
      proofImages: const [],
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 2: 결과

  void onResultSelected(PassResultStatusButton result) {
    _checkToken++;
    state = state.copyWith(
      selectedResult: result,
      registerInfo: result == PassResultStatusButton.dontKnow
          ? state.registerInfo.copyWith(
              clearContactedDate: true,
              clearContactedTime: true,
            )
          : null,
      // 합격 → 다른 결과 → 합격으로 바꾸면 이전 이미지를 되살리지 않는다.
      proofImages: result == PassResultStatusButton.pass
          ? null
          : const <RegisterProofImageModel>[],
    );
  }

  Future<void> _checkRegistration() async {
    // 같은 화면·선택에서 보낸 요청을 기다리는 중이면 중복 탭은 무시.
    // 뒤로 가기·선택 변경으로 번호가 바뀌었으면 새로 보낼 수 있다.
    if (_inFlightCheckToken != null && _inFlightCheckToken == _checkToken) {
      return;
    }
    final requested = state.selectedResult;
    final postingId = state.registerInfo.postingId;
    final stageId = state.registerInfo.stageId;
    if (requested == null || postingId == null || stageId == null) return;

    final token = ++_checkToken;
    _inFlightCheckToken = token;
    final checkResult = await ref
        .read(registerRepositoryProvider)
        .postCheckRegistration(
          postingId,
          stageId,
          requested.toRegisterResultType(),
        );
    if (_inFlightCheckToken == token) _inFlightCheckToken = null;
    if (_disposed) return;

    // 응답을 기다리는 동안 화면·선택이 바뀌었으면 무시한다.
    final current = state;
    if (token != _checkToken ||
        current.step != RegisterStep.result ||
        current.selectedResult != requested ||
        current.registerInfo.postingId != postingId ||
        current.registerInfo.stageId != stageId) {
      return;
    }

    switch (checkResult) {
      case Ok(:final value):
        switch (value) {
          case RegistrationCheckType.newRegistration:
            _moveToNextStep(from: RegisterStep.result);
          case RegistrationCheckType.confirmRequired:
            state = state.copyWith(isChangeModalVisible: true);
          case RegistrationCheckType.duplicate:
            _toast('이미 등록한 결과입니다', isAlarm: true);
            state = state.copyWith(clearSelectedResult: true);
        }
      case Err():
        _toast(_errorToastMessage);
    }
  }

  void onChangeModalConfirmClick() {
    if (!state.isChangeModalVisible) return;
    state = state.copyWith(isChangeModalVisible: false);
    _moveToNextStep(from: RegisterStep.result);
  }

  void onChangeModalCancelClick() {
    state = state.copyWith(isChangeModalVisible: false);
  }

  // ---------------------------------------------------------------------------
  // STEP 3: 날짜·시간·채널

  void onDateSelected(DateTime date) {
    final dateString =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    _updateContactDateTime(
      state.registerInfo.copyWith(contactedDate: dateString),
    );
  }

  void onTimeSelected(int hour, int minute) {
    final timeString =
        '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    _updateContactDateTime(
      state.registerInfo.copyWith(contactedTime: timeString),
    );
  }

  void _updateContactDateTime(RegisterModel updated) {
    state = state.copyWith(registerInfo: updated);
    final bothSelected =
        updated.contactedDate != null && updated.contactedTime != null;
    if (bothSelected && !state.isContactDateTimeValid) {
      _toast('현재 시간 이후로는 선택할 수 없어요');
    }
  }

  void onChannelToggled(NotificationChannelType channel) {
    final current = state.registerInfo.contactedMethod;
    final toggled = current.contains(channel)
        ? current.where((e) => e != channel).toList()
        : [...current, channel];
    state = state.copyWith(
      registerInfo: state.registerInfo.copyWith(contactedMethod: toggled),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 4: 합격 인증

  /// [이미지 추가]/[합격 인증 첨부] 영역. 더 넣을 수 없으면 토스트만.
  void onAddImageClick() {
    final remaining = state.remainingProofImageCount;
    if (remaining <= 0) {
      _toast(_imageLimitToastMessage);
      return;
    }
    state = state.copyWith(sideEffect: OpenImagePicker(remaining));
  }

  void onImagesPicked(List<PickedProofImage> picked) {
    if (picked.isEmpty || state.step != RegisterStep.passProof) return;

    final existing = state.proofImages.map((e) => e.path).toSet();
    final fresh = <PickedProofImage>[];
    for (final p in picked) {
      if (existing.add(p.path)) fresh.add(p);
    }
    if (fresh.isEmpty) return;

    final remaining = state.remainingProofImageCount;
    final accepted = fresh.take(remaining < 0 ? 0 : remaining).toList();
    if (fresh.length > accepted.length) _toast(_imageLimitToastMessage);
    if (accepted.isEmpty) return;

    final newImages = accepted.map(toProofImage).toList();
    state = state.copyWith(proofImages: [...state.proofImages, ...newImages]);

    for (final image in newImages) {
      if (image.isValid) _uploadProofImage(image);
    }
  }

  Future<void> _uploadProofImage(RegisterProofImageModel image) async {
    final result = await ref
        .read(registerRepositoryProvider)
        .postVerificationImage(image.path, image.fileName);
    if (_disposed) return;
    _updateProofImage(
      image.path,
      (e) => switch (result) {
        Ok(:final value) => e.copyWith(imageId: value),
        Err(:final error) => e.copyWith(error: _uploadErrorType(error)),
      },
    );
  }

  void _updateProofImage(
    String path,
    RegisterProofImageModel Function(RegisterProofImageModel) transform,
  ) {
    // 결과·전형을 바꿔 목록이 비워졌으면 아무것도 하지 않는다.
    if (!state.proofImages.any((e) => e.path == path)) return;
    state = state.copyWith(
      proofImages: [
        for (final e in state.proofImages) e.path == path ? transform(e) : e,
      ],
    );
  }

  void onRemoveImage(String path) {
    final images = state.proofImages;
    final index = images.indexWhere((e) => e.path == path);
    if (index < 0) return;
    // 목록에는 정상·실패와 관계없이 최소 1개를 남긴다.
    if (images.length == 1) {
      _toast('다른 이미지를 추가한 후 삭제해주세요.');
      return;
    }
    state = state.copyWith(proofImages: [...images]..removeAt(index));
  }

  // ---------------------------------------------------------------------------
  // STEP 5: 확인·등록

  void onAlarmAgreeToggled(bool checked) {
    state = state.copyWith(
      registerInfo: state.registerInfo.copyWith(alarmEnabled: checked),
    );
  }

  void onTermAgreeToggled(bool checked) {
    state = state.copyWith(
      registerInfo: state.registerInfo.copyWith(anonymous: checked),
    );
  }

  Future<void> _register() async {
    if (state.registerUiState is RegisterUiStateLoading) return;
    final selected = state.selectedResult;
    if (selected == null) return;
    final isPass = selected == PassResultStatusButton.pass;
    final imageIds = isPass
        ? state.confirmedProofImages.map((e) => e.imageId!).toList()
        : const <int>[];
    if (isPass && imageIds.isEmpty) return;

    final registerInfo = state.registerInfo.copyWith(
      result: selected.toRegisterResultType(),
      verificationImageIds: imageIds,
    );
    state = state.copyWith(registerUiState: const RegisterUiStateLoading());

    final response = await ref
        .read(registerRepositoryProvider)
        .postRegister(registerInfo);
    if (_disposed) return;

    switch (response) {
      case Ok(:final value):
        state = state.copyWith(
          registerInfo: registerInfo,
          registrationResult: value,
          registerUiState: const RegisterUiStateSuccess(),
        );
        _moveToNextStep(from: RegisterStep.confirm);
      case Err(:final error):
        final code = _errorCode(error);
        state = state.copyWith(
          registerUiState: RegisterUiStateFailure(error.toString()),
        );
        if (code != null && _imageErrorCodes.contains(code)) {
          // 서버가 이미지 id를 쓸 수 없다고 하면(24시간 지나 삭제 등) 같은 id로
          // 다시 보내도 계속 실패한다. 어떤 id가 문제인지는 알려주지 않으므로
          // 보낸 이미지를 기기 파일로 다시 올려 새 id를 받고 STEP 4로 돌아간다.
          final resend = state.confirmedProofImages;
          final paths = {for (final e in resend) e.path};
          state = state.copyWith(
            step: RegisterStep.passProof,
            confirmedProofImages: const [],
            proofImages: [
              for (final e in state.proofImages)
                paths.contains(e.path) ? e.copyWith(clearImageId: true) : e,
            ],
          );
          for (final e in resend) {
            _uploadProofImage(e);
          }
          _toast('합격 인증 이미지를 다시 올리고 있어요. 완료되면 다시 등록해주세요.');
        } else if (code == 'DUPLICATE_REGISTRATION') {
          _toast('이미 등록한 결과입니다', isAlarm: true);
        } else {
          state = state.copyWith(
            registerUiState: RegisterUiStateSubmissionFailure(error.toString()),
          );
        }
    }
  }

  /// Android `RegisterViewModel.finish()`(#141 이후) — 결과와 상관없이 공고
  /// 상세에서 왔으면 그 상세로, 탭에서 왔으면 홈으로 돌아간다. 합격 결과도
  /// 인증 승인 전이라 서버가 합격카드를 내려주지 않으므로(card == null)
  /// 합격카드 화면으로 보내면 버튼이 아무 동작도 하지 않았다.
  void onFinishClick() {
    final jobId = _jobId;
    if (jobId != null) {
      state = state.copyWith(sideEffect: NavigateToJobDetail(jobId));
      return;
    }

    state = state.copyWith(sideEffect: const NavigateToHome());
  }

  void consumeSideEffect() {
    state = state.copyWith(clearSideEffect: true);
  }
}

const _imageErrorCodes = {
  'IMAGE_NOT_FOUND',
  'IMAGE_NOT_OWNED',
  'IMAGE_ALREADY_ATTACHED',
  'IMAGE_COUNT_INVALID',
  'IMAGE_REQUIRED',
};

String? _errorCode(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is Map && data['code'] is String) return data['code'] as String;
  return null;
}

RegisterProofImageErrorType _uploadErrorType(Object error) {
  if (error is DioException && error.response?.statusCode == 413) {
    return RegisterProofImageErrorType.sizeExceeded;
  }
  return RegisterProofImageErrorType.loadFailed;
}
