import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/navigator_ext.dart';
import '../../../core/image/image_saver.dart';
import '../../../core/type/button_type.dart';
import '../../../core/widgets/haphap_nav_bar.dart' show AppNavTab;
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../../core/widgets/toast/toast_bottom_inset.dart';
import '../../../data/model/register/register_pass_card_model.dart';
import '../../navigation/navigation_page.dart';
import '../../navigation/navigation_riverpod.dart';

/// Android `RegisterPassCardScreen.kt` + `RegisterPassCardViewModel.kt`에 대응.
/// 합격 등록 후 보여주는 축하 카드 화면 — 등록 탭 위에 별도 destination으로
/// push된다. 배경/로고가 모두 로드되면 카드를 사진첩에 저장할 수 있다.
class RegisterPassCardPage extends StatefulWidget {
  const RegisterPassCardPage({super.key, required this.passCard});

  final RegisterPassCardModel passCard;

  @override
  State<RegisterPassCardPage> createState() => _RegisterPassCardPageState();
}

class _RegisterPassCardPageState extends State<RegisterPassCardPage> {
  final _cardKey = GlobalKey();
  final _imageSaver = const ImageSaver();

  bool _isBackgroundLoaded = false;
  bool _isLogoLoaded = false;

  bool get _isSaveEnabled => _isBackgroundLoaded && _isLogoLoaded;

  void _onBackgroundLoaded() {
    if (mounted && !_isBackgroundLoaded) {
      setState(() => _isBackgroundLoaded = true);
    }
  }

  void _onLogoLoaded() {
    if (mounted && !_isLogoLoaded) setState(() => _isLogoLoaded = true);
  }

  void _navigateToHome() {
    // 새 메인 화면이 직전 탭(등록)으로 뜨지 않도록 홈 탭을 먼저 지정한다.
    ProviderScope.containerOf(
      context,
    ).read(navigationProvider.notifier).setTab(AppNavTab.home);
    Navigator.of(context).pushAndClearBackStack(const NavigationPage());
  }

  Future<void> _savePassCardImage() async {
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    // Android `onSavePermissionDenied`도 아직 토스트 없이 조용히 끝난다.
    if (!await _imageSaver.requestAccess()) return;

    try {
      await _imageSaver.saveToGallery(boundary, pixelRatio: pixelRatio);
      showHapHapToast(
        const HapHapToastVisuals(message: '합격 카드 저장 완료!', isAlarm: false),
      );
    } catch (e) {
      debugPrint('이미지 저장에 실패했어요: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final passCard = widget.passCard;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 36),
                    Text(
                      '${passCard.userName}님의 합격을 축하드려요!',
                      style: AppTextStyles.subtitleBold22.copyWith(
                        color: AppColors.gray800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '기다려온 순간, 진심으로 축하드려요',
                      style: AppTextStyles.bodySemiBold13.copyWith(
                        color: AppColors.gray400,
                      ),
                    ),
                    const SizedBox(height: 31),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 12,
                        right: 12,
                        bottom: 18,
                      ),
                      child: AspectRatio(
                        aspectRatio: 296 / 524,
                        child: RepaintBoundary(
                          key: _cardKey,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                UrlImage(
                                  url: passCard.backgroundImageUrl,
                                  fit: BoxFit.cover,
                                  crossfade: false,
                                  onSuccess: _onBackgroundLoaded,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 22,
                                    right: 22,
                                    top: 26,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      UrlImage(
                                        url: passCard.logoUrl,
                                        fit: BoxFit.contain,
                                        height: 44,
                                        crossfade: false,
                                        onSuccess: _onLogoLoaded,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        '${passCard.companyName} ${passCard.recruitName}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodyBold18
                                            .copyWith(
                                              color: AppColors.primary100,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: ToastBottomInset(
                  child: Row(
                    children: [
                      Expanded(
                        child: HapHapBasicButton(
                          text: '홈으로',
                          textStyle: AppTextStyles.bodyBold18,
                          colorType: const HapHapButtonTypeUnSelected(),
                          onClick: _navigateToHome,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HapHapBasicButton(
                          text: '저장하기',
                          textStyle: AppTextStyles.bodyBold18,
                          colorType: HapHapButtonTypePrimary(
                            enabled: _isSaveEnabled,
                          ),
                          onClick: _savePassCardImage,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
