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

  final RegisterUiState registerUiState;
  final RegistrationModel? registrationResult;

  /// 한 번 소비되면 지워지는 내비게이션 이벤트. [RegisterSideEffect] 참고.
  final RegisterSideEffect? sideEffect;

  /// 형식·용량을 통과한 이미지 수(제목의 n/3). 업로드 중인 것도 센다.
  int get validProofImageCount => proofImages.where((e) => e.isValid).length;

  int get remainingProofImageCount => maxProofImageCount - validProofImageCount;

  /// 업로드까지 끝나 등록에 쓸 이미지(STEP 5 미리보기에도 쓴다).
  List<RegisterProofImageModel> get uploadedProofImages =>
      proofImages.where((e) => e.isUploaded).toList();

  bool get _isUploadingProofImage =>
      proofImages.any((e) => e.isValid && e.imageId == null);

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
    // 업로드가 끝난 이미지가 1장 이상이고, 올리는 중인 이미지가 없을 때.
    RegisterStep.passProof =>
      uploadedProofImages.isNotEmpty && !_isUploadingProofImage,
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
  bool _checking = false;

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
    final previous = state.step.previous(state.selectedResult);
    if (previous == null) return false;
    state = state.copyWith(step: previous, isChangeModalVisible: false);
    return true;
  }

  void _moveToNextStep({required RegisterStep from}) {
    if (state.step != from) return;
    final next = state.step.next(state.selectedResult);
    if (next == null) return;
    state = state.copyWith(step: next);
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
    if (_checking) return;
    final requested = state.selectedResult;
    final postingId = state.registerInfo.postingId;
    final stageId = state.registerInfo.stageId;
    if (requested == null || postingId == null || stageId == null) return;

    _checking = true;
    final checkResult = await ref
        .read(registerRepositoryProvider)
        .postCheckRegistration(
          postingId,
          stageId,
          requested.toRegisterResultType(),
        );
    _checking = false;
    if (_disposed) return;

    // 응답을 기다리는 동안 화면·선택이 바뀌었으면 무시한다.
    final current = state;
    if (current.step != RegisterStep.result ||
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
    var images = [...state.proofImages, ...newImages];
    // 목록은 최대 3개 — 넘치면 오래된 실패 항목부터 뺀다.
    while (images.length > maxProofImageCount) {
      final failedIndex = images.indexWhere((e) => !e.isValid);
      if (failedIndex < 0) break;
      images = [...images]..removeAt(failedIndex);
    }
    state = state.copyWith(proofImages: images);

    for (final image in newImages) {
      if (image.isValid && images.any((e) => e.path == image.path)) {
        _uploadProofImage(image);
      }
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
        Err() => e.copyWith(error: RegisterProofImageErrorType.loadFailed),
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
    final target = images[index];
    if (target.isValid && state.validProofImageCount == 1) {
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
        ? state.uploadedProofImages.map((e) => e.imageId!).toList()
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
        // 입력값은 그대로 두고 STEP 5에 머문다.
        state = state.copyWith(
          registerUiState: RegisterUiStateFailure(error.toString()),
        );
        _toast(_errorToastMessage);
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
