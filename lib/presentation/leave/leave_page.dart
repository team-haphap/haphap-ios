import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/extensions/navigator_ext.dart';
import '../../core/type/button_type.dart';
import '../../core/widgets/button/haphap_basic_button.dart';
import '../../core/widgets/toast/toast_bottom_inset.dart';
import 'leave_complete_page.dart';
import 'leave_notifier.dart';
import 'type/leave_reason_type.dart';
import 'widgets/leave_check_item.dart';
import 'widgets/leave_top_bar.dart';

/// 회원 탈퇴 (Android `LeaveScreen.kt`에 대응).
class LeavePage extends ConsumerStatefulWidget {
  const LeavePage({super.key});

  @override
  ConsumerState<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends ConsumerState<LeavePage> {
  final _etcReasonController = TextEditingController();
  final _etcReasonFocusNode = FocusNode();
  final _scrollController = ScrollController();
  double _lastKeyboardInset = 0;

  @override
  void initState() {
    super.initState();
    _etcReasonController.addListener(
      () => ref
          .read(leaveProvider.notifier)
          .onEtcReasonChanged(_etcReasonController.text),
    );
    _etcReasonFocusNode.addListener(() {
      if (_etcReasonFocusNode.hasFocus) _scrollToBottom(animate: true);
    });
  }

  @override
  void dispose() {
    _etcReasonController.dispose();
    _etcReasonFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// '기타' 입력란 아래의 글자수 카운터와 하단 버튼이 모두 보이도록
  /// 맨 아래로 스크롤한다(QA SET003-1-1). 레이아웃이 끝난 다음 프레임에 잰다.
  void _scrollToBottom({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final bottom = _scrollController.position.maxScrollExtent;
      if (animate) {
        _scrollController.animateTo(
          bottom,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(bottom);
      }
    });
  }

  /// 키보드가 올라오는 동안 화면이 줄어드는 만큼 계속 맨 아래를 따라간다.
  void _followKeyboard(double keyboardInset) {
    if (keyboardInset > _lastKeyboardInset && _etcReasonFocusNode.hasFocus) {
      _scrollToBottom(animate: false);
    }
    _lastKeyboardInset = keyboardInset;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leaveProvider);
    final notifier = ref.read(leaveProvider.notifier);

    ref.listen(leaveProvider, (previous, next) {
      if (next.isLeaveCompleted && previous?.isLeaveCompleted != true) {
        Navigator.of(context).pushAndClearBackStack(const LeaveCompletePage());
      }
    });

    void onBackClick() => Navigator.of(context).pop();

    _followKeyboard(MediaQuery.viewInsetsOf(context).bottom);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              LeaveTopBar(onBackClick: onBackClick),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        '탈퇴 유의사항',
                        style: AppTextStyles.captionMedium12.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // TODO: 탈퇴 유의 사항 기입
                      Container(
                        height: 400,
                        decoration: BoxDecoration(
                          color: AppColors.gray200,
                          borderRadius: BorderRadius.circular(19),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.gray200,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '탈퇴 사유를 선택해주세요(필수)',
                        style: AppTextStyles.bodySemiBold14.copyWith(
                          color: AppColors.gray700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final reason in LeaveReasonType.values)
                        LeaveCheckItem(
                          text: reason.text,
                          onCheckedChange: (_) {
                            notifier.onReasonClick(reason);
                            if (reason == LeaveReasonType.etc &&
                                ref.read(leaveProvider).selectedReason ==
                                    reason) {
                              _scrollToBottom(animate: true);
                            }
                          },
                          checked: reason == state.selectedReason,
                          isEtc: reason == LeaveReasonType.etc,
                          etcReasonController: _etcReasonController,
                          etcReasonFocusNode: _etcReasonFocusNode,
                        ),
                      const SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ToastBottomInset(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: HapHapBasicButton(
                                    text: '취소',
                                    textStyle: AppTextStyles.bodyBold18,
                                    colorType: const HapHapButtonTypeCancel(),
                                    onClick: onBackClick,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: HapHapBasicButton(
                                    text: '탈퇴하기',
                                    textStyle: AppTextStyles.bodyBold18,
                                    colorType: HapHapButtonTypePrimary(
                                      enabled: state.isButtonEnabled,
                                    ),
                                    onClick: () => notifier.onLeaveClick(
                                      _etcReasonController.text,
                                    ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
