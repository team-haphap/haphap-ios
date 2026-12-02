import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/image/image_picking.dart';
import '../../../core/type/button_type.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/error/haphap_error_view.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../core/widgets/toast/toast_bottom_inset.dart';
import '../../../core/widgets/topbar/haphap_text_top_bar.dart';
import '../widgets/mypage_profile_section.dart' show defaultProfileImageAsset;
import 'profile_notifier.dart';

/// 프로필 수정 (Android `ProfileScreen.kt`에 대응).
/// 저장하지 않고 뒤로 가면 바꾼 내용은 버려진다.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
    // 한글 조합 중인지까지 함께 넘긴다(조합 중인 자음·모음은 오류가 아님).
    _controller.addListener(() {
      final value = _controller.value;
      ref
          .read(profileProvider.notifier)
          .onNicknameChanged(
            value.text,
            isComposing:
                value.composing.isValid && !value.composing.isCollapsed,
          );
    });
    ref.read(profileProvider.notifier).onNicknameLoaded = (nickname) {
      if (!mounted) return;
      _controller.value = TextEditingValue(
        text: nickname,
        selection: TextSelection.collapsed(offset: nickname.length),
      );
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await pickSingleGalleryImage();
    if (file == null || !mounted) return;
    ref
        .read(profileProvider.notifier)
        .onImageSelected(PickedProfileImage(path: file.path, name: file.name));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final notifier = ref.read(profileProvider.notifier);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HapHapTextTopBar(
                text: '프로필 수정',
                onBackClick: () => Navigator.of(context).maybePop(),
              ),
              if (state.isProfileError)
                const Expanded(child: HapHapErrorView(topPadding: 100))
              else
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 51),
                        Center(
                          child: _ProfileImage(
                            imageUrl: state.profileImageUrl,
                            localPath: state.selectedImage?.path,
                            onClick: _pickImage,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _NicknameSection(
                          controller: _controller,
                          focusNode: _focusNode,
                          status: state.nicknameStatus,
                          nickname: state.nickname,
                          enabled: state.isProfileLoaded,
                          onTooLong: notifier.onNicknameTooLong,
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  10,
                  20,
                  10 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: ToastBottomInset(
                  child: HapHapBasicButton(
                    text: '저장하기',
                    textStyle: AppTextStyles.bodyBold18,
                    colorType: HapHapButtonTypePrimary(
                      enabled: state.isSaveEnabled,
                    ),
                    onClick: notifier.onSaveClick,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileImage extends StatelessWidget {
  const _ProfileImage({
    required this.imageUrl,
    required this.localPath,
    required this.onClick,
  });

  final String imageUrl;
  final String? localPath;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    final path = localPath;
    final placeholder = Image.asset(
      defaultProfileImageAsset,
      width: 100,
      height: 100,
      fit: BoxFit.cover,
    );
    return NoRippleClickable(
      onTap: onClick,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: SizedBox(
          width: 110,
          height: 108,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gray200,
                  border: Border.all(color: AppColors.gray300),
                ),
                clipBehavior: Clip.antiAlias,
                child: path != null
                    // 고른 사진을 못 읽으면 지금 사진(또는 기본 사진)을 그대로 둔다.
                    ? Image.file(
                        File(path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => UrlImage(
                          url: imageUrl,
                          fit: BoxFit.cover,
                          placeholderAsset: defaultProfileImageAsset,
                        ),
                      )
                    : imageUrl.trim().isEmpty
                    ? placeholder
                    : UrlImage(
                        url: imageUrl,
                        fit: BoxFit.cover,
                        placeholderAsset: defaultProfileImageAsset,
                      ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gray300,
                    border: Border.all(color: AppColors.gray200),
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    'assets/icons/mypage/icn_profile_camera_29.svg',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NicknameSection extends StatelessWidget {
  const _NicknameSection({
    required this.controller,
    required this.focusNode,
    required this.status,
    required this.nickname,
    required this.enabled,
    required this.onTooLong,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ProfileNicknameStatus status;
  final String nickname;
  final bool enabled;
  final VoidCallback onTooLong;

  @override
  Widget build(BuildContext context) {
    final isError = status.isError;
    final isFocused = focusNode.hasFocus;
    final background = isError
        ? AppColors.subRed2
        : isFocused
        ? AppColors.sub100
        : AppColors.gray50;
    final border = isError
        ? AppColors.subRed
        : isFocused
        ? AppColors.primary100
        : AppColors.gray100;
    final messageColor = isError ? AppColors.subRed : AppColors.gray300;
    final messageStyle = AppTextStyles.captionSemiBold10.copyWith(
      color: messageColor,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '닉네임',
            style: AppTextStyles.bodySemiBold14.copyWith(
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: background,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              inputFormatters: [_MaxCharactersFormatter(onTooLong)],
              maxLines: 1,
              style: AppTextStyles.bodyMedium14.copyWith(
                color: AppColors.black,
              ),
              cursorColor: AppColors.black,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/mypage/icn_profile_alert_16.svg',
                width: 16,
                height: 16,
                colorFilter: ColorFilter.mode(messageColor, BlendMode.srcIn),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: status.message != null
                    ? Text(status.message!, style: messageStyle)
                    : Text.rich(
                        TextSpan(
                          style: messageStyle,
                          children: [
                            const TextSpan(text: '다른 사용자에게는 '),
                            TextSpan(
                              text: '익명의 ${nickname.trim()}',
                              style: const TextStyle(
                                color: AppColors.primary100,
                              ),
                            ),
                            const TextSpan(text: ' 으로 보여요'),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 5자를 넘는 입력은 받지 않고 안내만 띄운다(Android `InputTransformation`).
class _MaxCharactersFormatter extends TextInputFormatter {
  _MaxCharactersFormatter(this.onTooLong);

  final VoidCallback onTooLong;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.characters.length > nicknameMaxLength) {
      onTooLong();
      return oldValue;
    }
    return newValue;
  }
}
