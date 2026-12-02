import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/image/image_saver.dart';
import '../../../core/type/button_type.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/chip/haphap_filter_chip.dart';
import '../../../core/widgets/error/haphap_error_view.dart';
import '../../../core/widgets/haphap_nav_bar.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../core/widgets/skeleton/haphap_skeleton_box.dart';
import '../../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../../core/widgets/toast/toast_bottom_inset.dart';
import '../../mypage/mypage_navigation.dart';
import 'pass_card_detail_notifier.dart';

/// 합격카드 (Android `PassCardDetailScreen.kt`에 대응).
/// 같은 공고에 합격카드가 여러 전형이면 전형 칩으로 바꿔 본다.
class PassCardDetailPage extends ConsumerStatefulWidget {
  const PassCardDetailPage({
    super.key,
    required this.registrationId,
    this.selectFirstStage = false,
  });

  final int registrationId;

  /// 보관함에서 들어오면 전형 순서상 첫 전형을 기본으로 보여준다.
  final bool selectFirstStage;

  @override
  ConsumerState<PassCardDetailPage> createState() => _PassCardDetailPageState();
}

class _PassCardDetailPageState extends ConsumerState<PassCardDetailPage> {
  final _cardKey = GlobalKey();
  final _imageSaver = const ImageSaver();
  var _isSaving = false;

  PassCardDetailArgs get _args => (
    registrationId: widget.registrationId,
    selectFirstStage: widget.selectFirstStage,
  );

  Future<void> _save() async {
    if (_isSaving) return;
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    _isSaving = true;
    try {
      // Android도 권한 거부 시 토스트 없이 끝난다.
      if (!await _imageSaver.requestAccess()) return;
      await _imageSaver.saveToGallery(boundary, pixelRatio: pixelRatio);
      showHapHapToast(
        const HapHapToastVisuals(message: '합격 카드 저장 완료!', isAlarm: false),
      );
    } catch (e) {
      debugPrint('합격카드 저장 실패: $e');
    } finally {
      _isSaving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passCardDetailProvider(_args));
    final notifier = ref.read(passCardDetailProvider(_args).notifier);
    final card = state.card;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: NoRippleClickable(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: SvgPicture.asset(
                    'assets/icons/common/icn_back_30.svg',
                  ),
                ),
              ),
            ),
            Expanded(
              child: state.isError
                  ? const HapHapErrorView(topPadding: 100)
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          if (state.isInitialLoading || card == null)
                            const _TitleSkeleton()
                          else ...[
                            Text(
                              '${card.userName}님의 합격을 축하드려요!',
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
                          ],
                          if (state.showsStageChips && card != null) ...[
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final stage in card.stages) ...[
                                    if (stage != card.stages.first)
                                      const SizedBox(width: 8),
                                    HapHapFilterChip(
                                      content: FilterChipTextContent(
                                        stage.stageName,
                                      ),
                                      selectedColor: AppColors.primary100,
                                      isFilterSelected:
                                          stage.registrationId ==
                                          state.selectedRegistrationId,
                                      onFilterClick: () => notifier
                                          .onStageClick(stage.registrationId),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 12,
                              right: 12,
                              bottom: 20,
                            ),
                            child: AspectRatio(
                              aspectRatio: 296 / 524,
                              child:
                                  state.isInitialLoading ||
                                      state.isCardLoading ||
                                      card == null
                                  ? const HapHapSkeletonBox(radius: 18)
                                  : RepaintBoundary(
                                      key: _cardKey,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(18),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            UrlImage(
                                              url: card.backgroundImageUrl,
                                              fit: BoxFit.cover,
                                              crossfade: false,
                                              onSuccess:
                                                  notifier.onBackgroundLoaded,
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
                                                    url: card.logoUrl,
                                                    height: 44,
                                                    crossfade: false,
                                                    onSuccess:
                                                        notifier.onLogoLoaded,
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    '${card.companyName} ${card.recruitName}',
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: AppTextStyles
                                                        .bodyBold18
                                                        .copyWith(
                                                          color: AppColors
                                                              .primary100,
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
            if (state.isInitialLoading)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 9),
                child: Row(
                  children: [
                    Expanded(child: HapHapSkeletonBox(height: 50, radius: 8)),
                    SizedBox(width: 12),
                    Expanded(child: HapHapSkeletonBox(height: 50, radius: 8)),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 9),
                child: ToastBottomInset(
                  child: Row(
                    children: [
                      Expanded(
                        child: HapHapBasicButton(
                          text: '홈으로',
                          textStyle: AppTextStyles.bodyBold18,
                          colorType: const HapHapButtonTypeUnSelected(),
                          onClick: () => goToMainTab(context, AppNavTab.home),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HapHapBasicButton(
                          text: '저장하기',
                          textStyle: AppTextStyles.bodyBold18,
                          colorType: HapHapButtonTypePrimary(
                            enabled: state.isSaveEnabled,
                          ),
                          onClick: _save,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TitleSkeleton extends StatelessWidget {
  const _TitleSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HapHapSkeletonBox(width: 240, height: 24),
        SizedBox(height: 8),
        HapHapSkeletonBox(width: 160, height: 14),
      ],
    );
  }
}
