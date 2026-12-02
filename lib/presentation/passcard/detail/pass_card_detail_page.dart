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
import '../../../core/widgets/skeleton/haphap_skeleton_box.dart';
import '../../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../../core/widgets/toast/toast_bottom_inset.dart';
import '../../mypage/mypage_navigation.dart';
import '../widgets/pass_card_image.dart';
import '../widgets/pass_card_save_button.dart';
import 'pass_card_detail_notifier.dart';
import '../../../core/widgets/skeleton/haphap_content_skeletons.dart';

/// 합격카드 (Android `PassCardDetailScreen.kt`에 대응).
/// 같은 공고에 합격카드가 여러 전형이면 전형 칩으로 바꿔 본다.
class PassCardDetailPage extends ConsumerStatefulWidget {
  const PassCardDetailPage({
    super.key,
    required this.registrationId,
    this.selectFirstStage = false,
    this.isCelebration = false,
  });

  final int registrationId;
  final bool isCelebration;

  /// 보관함에서 들어오면 전형 순서상 첫 전형을 기본으로 보여준다.
  final bool selectFirstStage;

  @override
  ConsumerState<PassCardDetailPage> createState() => _PassCardDetailPageState();
}

class _PassCardDetailPageState extends ConsumerState<PassCardDetailPage> {
  final _cardKey = GlobalKey();
  final _imageSaver = const ImageSaver();
  int _pendingSaves = 0;

  PassCardDetailArgs get _args => (
    registrationId: widget.registrationId,
    selectFirstStage: widget.selectFirstStage,
  );

  Future<void> _save() async {
    if (!ref.read(passCardDetailProvider(_args)).isSaveEnabled) return;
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
      debugPrint('합격카드 저장 실패: $e');
    } finally {
      if (mounted) setState(() => _pendingSaves--);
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: state.isInitialLoading || card == null
                                ? const _TitleSkeleton()
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${card.userName}님의 합격을 축하드려요!',
                                        style: AppTextStyles.subtitleBold22
                                            .copyWith(color: AppColors.gray800),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '기다려온 순간, 진심으로 축하드려요',
                                        style: AppTextStyles.bodySemiBold13
                                            .copyWith(color: AppColors.gray400),
                                      ),
                                    ],
                                  ),
                          ),
                          if (!widget.isCelebration &&
                              state.isInitialLoading) ...[
                            const SizedBox(height: 20),
                            const HapHapSkeletonChips(
                              widths: [41, 53, 77, 102, 68],
                            ),
                          ] else if (!widget.isCelebration &&
                              state.showsStageChips &&
                              card != null) ...[
                            const SizedBox(height: 20),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Row(
                                children: [
                                  for (final stage in card.stages) ...[
                                    if (stage != card.stages.first)
                                      const SizedBox(width: 8),
                                    HapHapFilterChip(
                                      content: FilterChipTextContent(
                                        stage.stageName,
                                      ),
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
                          SizedBox(
                            height: widget.isCelebration
                                ? 12
                                : state.isInitialLoading ||
                                      state.showsStageChips
                                ? 22
                                : 78,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: widget.isCelebration ? 32 : 20,
                            ),
                            child:
                                state.isInitialLoading ||
                                    state.isCardLoading ||
                                    card == null
                                ? AspectRatio(
                                    aspectRatio: widget.isCelebration
                                        ? 296 / 524
                                        : 320 / 440,
                                    child: HapHapSkeletonBox(
                                      radius: widget.isCelebration ? 18 : 8,
                                    ),
                                  )
                                : RepaintBoundary(
                                    key: _cardKey,
                                    child: PassCardImage(
                                      key: ValueKey(card.id),
                                      compact: !widget.isCelebration,
                                      backgroundUrl: card.backgroundImageUrl,
                                      logoUrl: card.logoUrl,
                                      title:
                                          '${card.companyName} ${card.recruitName}',
                                      onBackgroundLoaded: () =>
                                          notifier.onBackgroundLoaded(card.id),
                                      onLogoLoaded: () =>
                                          notifier.onLogoLoaded(card.id),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
            ),
            if (state.isInitialLoading)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 9),
                child: Row(
                  children: [
                    Expanded(child: HapHapSkeletonBox(height: 49, radius: 8)),
                    SizedBox(width: 12),
                    Expanded(child: HapHapSkeletonBox(height: 49, radius: 8)),
                  ],
                ),
              )
            else if (!state.isError)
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
                        child: PassCardSaveButton(
                          enabled: state.isSaveEnabled,
                          isSaving: _pendingSaves > 0,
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
        SizedBox(height: 6),
        HapHapSkeletonBox(width: 296, height: 19),
        SizedBox(height: 12),
        HapHapSkeletonBox(width: 203, height: 11),
        SizedBox(height: 3),
      ],
    );
  }
}
