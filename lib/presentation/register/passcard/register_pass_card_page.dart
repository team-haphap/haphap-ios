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
import '../../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../../core/widgets/toast/toast_bottom_inset.dart';
import '../../../data/model/register/register_pass_card_model.dart';
import '../../navigation/navigation_page.dart';
import '../../navigation/navigation_riverpod.dart';
import '../../passcard/widgets/pass_card_image.dart';
import '../../passcard/widgets/pass_card_save_button.dart';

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
  int _pendingSaves = 0;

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
    if (!_isSaveEnabled) return;
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    setState(() => _pendingSaves++);
    try {
      if (!await _imageSaver.saveToGallery(boundary, pixelRatio: pixelRatio)) {
        return;
      }
      if (!mounted) return;
      showHapHapToast(
        const HapHapToastVisuals(message: '합격 카드 저장 완료!', isAlarm: false),
      );
    } catch (e) {
      debugPrint('이미지 저장에 실패했어요: $e');
    } finally {
      if (mounted) setState(() => _pendingSaves--);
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
                      child: RepaintBoundary(
                        key: _cardKey,
                        child: PassCardImage(
                          compact: false,
                          backgroundUrl: passCard.backgroundImageUrl,
                          logoUrl: passCard.logoUrl,
                          title:
                              '${passCard.companyName} ${passCard.recruitName}',
                          onBackgroundLoaded: _onBackgroundLoaded,
                          onLogoLoaded: _onLogoLoaded,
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
                        child: PassCardSaveButton(
                          enabled: _isSaveEnabled,
                          isSaving: _pendingSaves > 0,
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
