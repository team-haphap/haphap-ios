import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/type/button_type.dart';
import '../../core/widgets/button/haphap_basic_button.dart';
import '../../core/widgets/button/haphap_refresh_button.dart';
import '../../core/widgets/image/url_image.dart';
import '../../core/widgets/toast/toast_bottom_inset.dart';
import '../register/register_page.dart';
import 'job_detail_riverpod.dart';
import 'job_detail_side_effect.dart';
import 'type/job_result_card_type.dart';
import 'widgets/job_detail_report_empty.dart';
import 'widgets/job_detail_title_section.dart';
import 'widgets/job_detail_top_bar.dart';
import 'widgets/job_participant_section.dart';
import 'widgets/job_result_card.dart';
import 'widgets/job_result_tab_row.dart';
import 'widgets/job_stage_step_row.dart';
import 'widgets/job_step_report_item.dart';

const _maxVisibleReports = 15;

/// Android `JobDetailScreen.kt`에 대응.
class JobDetailPage extends ConsumerWidget {
  const JobDetailPage({super.key, required this.postingId});

  final int postingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(jobDetailProvider(postingId));
    final notifier = ref.read(jobDetailProvider(postingId).notifier);

    ref.listen(jobDetailProvider(postingId), (previous, next) {
      final effect = next.sideEffect;
      if (effect != null && effect != previous?.sideEffect) {
        notifier.consumeSideEffect();
        if (effect is NavigateToRegister) {
          // Android `navigateToRegisterFromJobDetail` — 상세 위에 등록 화면을 띄운다.
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RegisterPage(jobId: effect.postingId),
            ),
          );
        }
      }
    });

    final reports = state.reports.take(_maxVisibleReports).toList();
    // 지금 선택한 전형의 집계가 왔을 때만 숫자를 보여준다.
    final selectedStageId = state.selectedTab < state.resultTabs.length
        ? state.resultTabs[state.selectedTab].stageId
        : null;
    final resultReady =
        selectedStageId != null && state.resultStageId == selectedStageId;
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(statusBarHeight + 44),
        child: SafeArea(
          bottom: false,
          child: JobDetailTopBar(
            // Android `dropUnlessResumed`에 대응 — 전환 애니메이션 중 연타로
            // 아래 화면까지 pop되지 않도록 현재 route일 때만 닫는다.
            onBackClick: () {
              if (ModalRoute.of(context)?.isCurrent ?? false) {
                Navigator.of(context).pop();
              }
            },
            // 공고 정보를 받기 전에는 막는다(notifier에서도 막음).
            onAlarmClick: notifier.onAlarmClick,
            onMoreClick: () {},
            isAlarmActive: state.isAlarmActive,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: IntrinsicHeight(
          child: Container(
            width: double.infinity,
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: ToastBottomInset(
              child: HapHapBasicButton(
                text: '등록하기',
                textStyle: AppTextStyles.bodyBold18,
                colorType: const HapHapButtonTypePrimary(),
                onClick: notifier.onRegisterClick,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            children: [
              const SizedBox(height: 12),
              JobDetailTitleSection(
                companyName: state.titleInfo.companyName,
                jobTitle: state.titleInfo.postingTitle,
                keywords: state.titleInfo.keywords,
                statusText: state.titleInfo.currentState,
              ),
              const SizedBox(height: 12),
              AspectRatio(
                aspectRatio: 360 / 190,
                child: UrlImage(url: state.bannerImageUrl, fit: BoxFit.cover),
              ),
              const SizedBox(height: 24),
              const _SectionTitle('전형 단계'),
              const SizedBox(height: 9),
              JobStageStepRow(steps: state.stages),
              const SizedBox(height: 24),
              const _SectionTitle('전형별 등록 결과'),
              const SizedBox(height: 12),
              JobResultTabRow(
                stages: state.resultTabs,
                selectedStage: state.selectedTab,
                onStageClick: notifier.updateSelectedTab,
              ),
              const SizedBox(height: 13),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: JobResultCard(
                        type: JobResultCardType.pass,
                        count: resultReady ? state.result.passCount : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: JobResultCard(
                        type: JobResultCardType.fail,
                        count: resultReady ? state.result.failCount : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: JobResultCard(
                        type: JobResultCardType.pending,
                        count: resultReady ? state.result.pendingCount : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              JobParticipantSection(
                registeredCount: state.participant.registeredCount,
                profileImages: state.participant.profileImages,
                additionalCount: state.participant.additionalParticipantCount,
              ),
              const SizedBox(height: 24),
              const Divider(height: 2, thickness: 2, color: AppColors.gray100),
              const SizedBox(height: 24),
              const _SectionTitle('실시간 전형 제보'),
              const SizedBox(height: 12),
              if (reports.isEmpty)
                const JobDetailReportEmpty()
              else
                for (final report in reports)
                  JobStepReportItem(
                    time: report.time,
                    nickName: report.nickName,
                    result: report.result,
                    stage: report.stage,
                  ),
              // 맨 아래 제보 칩이 새로고침 버튼에 가리지 않게.
              const SizedBox(height: 12 + 64),
            ],
          ),
          Positioned(
            bottom: 10,
            right: 20,
            child: HapHapRefreshButton(onButtonClick: notifier.onRefreshClick),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: AppTextStyles.bodyBold18.copyWith(color: AppColors.gray800),
      ),
    );
  }
}
