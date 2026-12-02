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
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _etcReasonController.addListener(
      () => ref
          .read(leaveProvider.notifier)
          .onEtcReasonChanged(_etcReasonController.text),
    );
  }

  @override
  void dispose() {
    _etcReasonController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// '기타'를 고르면 입력란과 글자수 카운터, 하단 버튼이 함께 보이도록 맨
  /// 아래로 스크롤한다(QA SET003-1-1). 입력란이 그려진 다음 프레임에 잰다.
  /// 키보드가 올라올 때의 스크롤은 아래 [ScrollMetricsNotification]이 맡는다.
  void _scrollToBottomAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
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

    final isKeyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: !state.isLoading,
      child: AbsorbPointer(
        absorbing: state.isLoading,
        child: Scaffold(
          backgroundColor: AppColors.white,
          // iOS 키보드에는 닫기 키가 없어서, 입력란 바깥을 누르면 내린다.
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    LeaveTopBar(onBackClick: onBackClick),
                    Expanded(
                      // Android `d0aebeaf` — 키보드가 올라와 있는 동안 내용 높이가 바뀌면
                      // (키보드 등장, 입력란 늘어남) 맨 아래로 스크롤해서 입력란과
                      // 취소/탈퇴하기 버튼이 키보드 위에 함께 보이게 한다.
                      child: NotificationListener<ScrollMetricsNotification>(
                        onNotification: (notification) {
                          if (isKeyboardVisible &&
                              _scrollController.hasClients) {
                            final max =
                                _scrollController.position.maxScrollExtent;
                            if (_scrollController.offset != max) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && _scrollController.hasClients) {
                                  _scrollController.jumpTo(
                                    _scrollController.position.maxScrollExtent,
                                  );
                                }
                              });
                            }
                          }
                          return false;
                        },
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
                              // 디자인 '회원탈퇴_1' — 정책 안내는 공백 처리된 자리표시
                              // 박스(320×286). 화면 폭에 맞춰 같은 비율로 늘고 준다.
                              SizedBox(
                                height: 286,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD9D9D9),
                                    borderRadius: BorderRadius.circular(19),
                                  ),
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
                                  readOnly: state.isLoading,
                                  onCheckedChange: (_) {
                                    notifier.onReasonClick(reason);
                                    if (reason == LeaveReasonType.etc &&
                                        ref
                                                .read(leaveProvider)
                                                .selectedReason ==
                                            reason) {
                                      _scrollToBottomAfterLayout();
                                    }
                                  },
                                  checked: reason == state.selectedReason,
                                  isEtc: reason == LeaveReasonType.etc,
                                  etcReasonController: _etcReasonController,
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
                                            colorType:
                                                const HapHapButtonTypeCancel(),
                                            onClick: onBackClick,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: HapHapBasicButton(
                                            text: '탈퇴하기',
                                            disabledBackgroundColor:
                                                AppColors.gray100,
                                            disabledTextColor:
                                                AppColors.gray400,
                                            textStyle: AppTextStyles.bodyBold18,
                                            colorType: HapHapButtonTypePrimary(
                                              enabled: state.isButtonEnabled,
                                            ),
                                            onClick: () =>
                                                notifier.onLeaveClick(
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
