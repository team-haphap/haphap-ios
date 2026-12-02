import 'dart:async';

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/util/result.dart';
import '../../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../../data/model/mypage/mypage_summary_model.dart';
import '../mypage_riverpod.dart';

const nicknameMaxLength = 5;
const nicknameMinLength = 2;
const _nicknameDebounce = Duration(milliseconds: 500);

/// 입력 중 허용 문자(조합 중인 자음·모음 포함).
final _nicknameInputRegex = RegExp(r'^[가-힣ㄱ-ㅎㅏ-ㅣa-zA-Z0-9ㆍᆞᆢ·‥]*$');

/// 자음·모음 단독 글자.
final _loneJamoRegex = RegExp(r'[ㄱ-ㅎㅏ-ㅣ\u318D\u119E\u11A2]');

const _validationAttempts = 3;
const _validationRetryDelay = Duration(seconds: 1);

/// 저장 가능한 닉네임: 완성형 한글·영문·숫자 2~5자.
final _nicknameCompleteRegex = RegExp(r'^[가-힣a-zA-Z0-9]{2,5}$');

const saveSuccessMessage = '변경사항이 저장됐어요.';
const saveFailureMessage = '변경사항 저장에 실패했어요. 다시 시도해주세요.';

/// Android `ProfileNicknameStatus`에 대응.
enum ProfileNicknameStatus {
  normal(null),
  invalidCharacter('한글, 영문, 숫자만 사용할 수 있어요.'),
  duplicated('다른 사용자가 사용중인 닉네임이에요.'),
  tooLong('5자 이내로 입력해주세요.'),
  tooShort('2자 이상 입력해주세요.');

  const ProfileNicknameStatus(this.message);

  final String? message;

  bool get isError => this != normal;
}

/// 갤러리에서 고른 프로필 사진.
class PickedProfileImage {
  const PickedProfileImage({required this.path, required this.name});

  final String path;
  final String name;
}

/// Android `ProfileContract.State`에 대응.
class ProfileState {
  const ProfileState({
    this.profileImageUrl = '',
    this.selectedImage,
    this.nickname = '',
    this.nicknameStatus = ProfileNicknameStatus.normal,
    this.isNicknameChanged = false,
    this.isNicknameValid = false,
    this.isNicknameNotDuplicated = true,
    this.isSaving = false,
    this.isProfileLoaded = false,
    this.isProfileError = false,
  });

  final String profileImageUrl;
  final PickedProfileImage? selectedImage;

  /// 지금 입력된 닉네임("익명의 " 제외).
  final String nickname;
  final ProfileNicknameStatus nicknameStatus;
  final bool isNicknameChanged;
  final bool isNicknameValid;
  final bool isNicknameNotDuplicated;
  final bool isSaving;

  /// 지금 프로필을 받아 오기 전에는 입력을 막는다(받은 값이 입력을 덮지 않도록).
  final bool isProfileLoaded;
  final bool isProfileError;

  /// 바뀐 것이 있고, 닉네임이 형식·중복 검사를 통과했을 때만.
  bool get isSaveEnabled =>
      (isNicknameChanged || selectedImage != null) &&
      isNicknameValid &&
      isNicknameNotDuplicated &&
      !nicknameStatus.isError &&
      isProfileLoaded &&
      !isSaving;

  ProfileState copyWith({
    String? profileImageUrl,
    PickedProfileImage? selectedImage,
    bool clearSelectedImage = false,
    String? nickname,
    ProfileNicknameStatus? nicknameStatus,
    bool? isNicknameChanged,
    bool? isNicknameValid,
    bool? isNicknameNotDuplicated,
    bool? isSaving,
    bool? isProfileLoaded,
    bool? isProfileError,
  }) {
    return ProfileState(
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      selectedImage: clearSelectedImage
          ? null
          : (selectedImage ?? this.selectedImage),
      nickname: nickname ?? this.nickname,
      nicknameStatus: nicknameStatus ?? this.nicknameStatus,
      isNicknameChanged: isNicknameChanged ?? this.isNicknameChanged,
      isNicknameValid: isNicknameValid ?? this.isNicknameValid,
      isNicknameNotDuplicated:
          isNicknameNotDuplicated ?? this.isNicknameNotDuplicated,
      isSaving: isSaving ?? this.isSaving,
      isProfileLoaded: isProfileLoaded ?? this.isProfileLoaded,
      isProfileError: isProfileError ?? this.isProfileError,
    );
  }
}

/// Android `ProfileViewModel.kt`에 대응.
class ProfileNotifier extends AutoDisposeNotifier<ProfileState> {
  String _originalNickname = '';
  Timer? _debounce;
  var _inputGeneration = 0;
  var _lastComposing = false;
  var _disposed = false;

  /// 서버에서 받아 온 닉네임을 입력창에 넣어 달라는 요청(화면이 구독).
  void Function(String nickname)? onNicknameLoaded;

  @override
  ProfileState build() {
    ref.onDispose(() {
      _disposed = true;
      _debounce?.cancel();
    });
    Future.microtask(_getProfile);
    return const ProfileState();
  }

  Future<void> _getProfile() async {
    final result = await ref.read(myPageRepositoryProvider).getProfile();
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        _originalNickname = value.nickname;
        state = state.copyWith(
          nickname: value.nickname,
          isNicknameValid: _nicknameCompleteRegex.hasMatch(value.nickname),
          profileImageUrl: value.profileImageUrl,
          isProfileLoaded: true,
        );
        onNicknameLoaded?.call(value.nickname);
      case Err():
        state = state.copyWith(isProfileError: true);
    }
  }

  /// 5자를 넘는 입력은 막고 안내만 바꾼다(Android `InputTransformation`).
  void onNicknameTooLong() {
    state = state.copyWith(nicknameStatus: ProfileNicknameStatus.tooLong);
  }

  /// [isComposing]: 한글 조합 중(자음·모음만 있어도 아직 오류로 보지 않는다).
  void onNicknameChanged(String nickname, {bool isComposing = false}) {
    if (!state.isProfileLoaded) return;
    if (nickname == state.nickname &&
        isComposing == _lastComposing &&
        state.nicknameStatus != ProfileNicknameStatus.tooLong) {
      return;
    }
    _lastComposing = isComposing;
    _debounce?.cancel();
    final generation = ++_inputGeneration;

    final hasLoneJamo = _loneJamoRegex.hasMatch(nickname);
    final status =
        !_nicknameInputRegex.hasMatch(nickname) || (hasLoneJamo && !isComposing)
        ? ProfileNicknameStatus.invalidCharacter
        : nickname.characters.length < nicknameMinLength
        ? ProfileNicknameStatus.tooShort
        : ProfileNicknameStatus.normal;
    final isValid = _nicknameCompleteRegex.hasMatch(nickname);
    final isOriginal = nickname == _originalNickname;

    state = state.copyWith(
      nickname: nickname,
      nicknameStatus: status,
      isNicknameChanged: !isOriginal,
      isNicknameValid: isValid,
      // 내 지금 닉네임은 중복 검사 대상이 아니다. 나머지는 확인 전까지 막는다.
      isNicknameNotDuplicated: isOriginal,
    );

    if (isOriginal || !isValid) return;
    _debounce = Timer(
      _nicknameDebounce,
      () => _validateNickname(nickname, generation),
    );
  }

  Future<void> _validateNickname(
    String nickname,
    int generation, {
    int attempt = 0,
  }) async {
    final result = await ref
        .read(myPageRepositoryProvider)
        .getNicknameValidation(nickname);
    // 그 사이 입력이 바뀌었으면(같은 글자로 돌아왔어도) 옛 결과는 버린다.
    if (_disposed || generation != _inputGeneration) return;

    switch (result) {
      case Ok(value: NicknameValidationResult.available):
        state = state.copyWith(isNicknameNotDuplicated: true);
      case Ok(value: NicknameValidationResult.duplicated):
        state = state.copyWith(
          isNicknameNotDuplicated: false,
          nicknameStatus: ProfileNicknameStatus.duplicated,
        );
      case Ok(value: NicknameValidationResult.invalid):
        state = state.copyWith(
          isNicknameNotDuplicated: false,
          nicknameStatus: ProfileNicknameStatus.invalidCharacter,
        );
      case Err():
        // 일시 오류면 몇 번 더 확인한다. 끝내 실패하면 저장은 막아 둔다.
        if (attempt + 1 < _validationAttempts) {
          _debounce = Timer(
            _validationRetryDelay,
            () => _validateNickname(nickname, generation, attempt: attempt + 1),
          );
        }
    }
  }

  void onImageSelected(PickedProfileImage image) {
    state = state.copyWith(selectedImage: image);
  }

  Future<void> onSaveClick() async {
    if (!state.isSaveEnabled) return;
    final nickname = state.nickname;
    final image = state.selectedImage;
    final sendNickname = nickname != _originalNickname ? nickname : null;

    state = state.copyWith(isSaving: true);
    final result = await ref
        .read(myPageRepositoryProvider)
        .patchProfile(
          nickname: sendNickname,
          imagePath: image?.path,
          imageFileName: image?.name,
        );
    if (_disposed) return;

    switch (result) {
      case Ok(:final value):
        // 동시에 같은 닉네임을 저장하면 서버가 숫자를 붙여 저장할 수 있다.
        final savedNickname = value.nickname.isEmpty
            ? nickname
            : value.nickname;
        _originalNickname = savedNickname;
        final isSameInput = state.nickname == nickname;
        state = state.copyWith(
          isSaving: false,
          profileImageUrl: value.profileImageUrl.isEmpty
              ? null
              : value.profileImageUrl,
          clearSelectedImage: state.selectedImage == image,
          isNicknameChanged: state.nickname != savedNickname,
          isNicknameNotDuplicated: state.nickname == savedNickname
              ? true
              : state.isNicknameNotDuplicated,
        );
        if (isSameInput && savedNickname != nickname) {
          state = state.copyWith(nickname: savedNickname);
          onNicknameLoaded?.call(savedNickname);
        }
        _toast(saveSuccessMessage);
      case Err(:final error):
        state = state.copyWith(isSaving: false);
        // 닉네임 오류는 저장할 때 보낸 닉네임이 아직 입력돼 있을 때만 표시.
        final nicknameError = _nicknameErrorOf(error, sendNickname);
        if (nicknameError != null && state.nickname == sendNickname) {
          state = state.copyWith(
            isNicknameNotDuplicated: false,
            nicknameStatus: nicknameError,
          );
        }
        _toast(saveFailureMessage);
    }
  }

  ProfileNicknameStatus? _nicknameErrorOf(Object error, String? nickname) {
    if (nickname == null || error is! DioException) return null;
    final data = error.response?.data;
    final code = data is Map ? data['code'] : null;
    return switch (code) {
      'DUPLICATE_NICKNAME' ||
      'NICKNAME_DUPLICATED' => ProfileNicknameStatus.duplicated,
      'INVALID_NICKNAME_CHARACTER' => ProfileNicknameStatus.invalidCharacter,
      'INVALID_NICKNAME_LENGTH' =>
        nickname.characters.length < nicknameMinLength
            ? ProfileNicknameStatus.tooShort
            : ProfileNicknameStatus.tooLong,
      _ when error.response?.statusCode == 409 =>
        ProfileNicknameStatus.duplicated,
      _ => null,
    };
  }

  void _toast(String message) {
    showHapHapToast(HapHapToastVisuals(message: message, isAlarm: false));
  }
}

final profileProvider =
    NotifierProvider.autoDispose<ProfileNotifier, ProfileState>(
      ProfileNotifier.new,
    );
