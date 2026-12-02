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

  /// 바뀐 것이 있고, 닉네임이 형식·중복 검사를 통과했을 때만.
  bool get isSaveEnabled =>
      (isNicknameChanged || selectedImage != null) &&
      isNicknameValid &&
      isNicknameNotDuplicated &&
      !nicknameStatus.isError &&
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
    );
  }
}

/// Android `ProfileViewModel.kt`에 대응.
class ProfileNotifier extends AutoDisposeNotifier<ProfileState> {
  String _originalNickname = '';
  Timer? _debounce;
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
    if (result case Ok(:final value)) {
      _originalNickname = value.nickname;
      state = state.copyWith(
        nickname: value.nickname,
        isNicknameValid: _nicknameCompleteRegex.hasMatch(value.nickname),
        profileImageUrl: value.profileImageUrl,
      );
      onNicknameLoaded?.call(value.nickname);
    }
  }

  /// 5자를 넘는 입력은 막고 안내만 바꾼다(Android `InputTransformation`).
  void onNicknameTooLong() {
    state = state.copyWith(nicknameStatus: ProfileNicknameStatus.tooLong);
  }

  void onNicknameChanged(String nickname) {
    if (nickname == state.nickname &&
        state.nicknameStatus != ProfileNicknameStatus.tooLong) {
      return;
    }
    _debounce?.cancel();

    final status = !_nicknameInputRegex.hasMatch(nickname)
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
    _debounce = Timer(_nicknameDebounce, () => _validateNickname(nickname));
  }

  Future<void> _validateNickname(String nickname) async {
    final result = await ref
        .read(myPageRepositoryProvider)
        .getNicknameValidation(nickname);
    // 그 사이 입력이 바뀌었으면 옛 결과는 버린다.
    if (_disposed || state.nickname != nickname) return;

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
        // 확인에 실패하면 저장을 막아 둔 채로 둔다(Android와 동일).
        break;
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
        if (error is DioException && error.response?.statusCode == 409) {
          state = state.copyWith(
            isNicknameNotDuplicated: false,
            nicknameStatus: ProfileNicknameStatus.duplicated,
          );
        }
        _toast(saveFailureMessage);
    }
  }

  void _toast(String message) {
    showHapHapToast(HapHapToastVisuals(message: message, isAlarm: false));
  }
}

final profileProvider =
    NotifierProvider.autoDispose<ProfileNotifier, ProfileState>(
      ProfileNotifier.new,
    );
