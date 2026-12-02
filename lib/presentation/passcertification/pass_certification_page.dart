import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/error/haphap_error_view.dart';
import '../../core/widgets/refresh/haphap_pull_refresh.dart';
import '../../core/widgets/topbar/haphap_text_top_bar.dart';
import '../mypage/mypage_navigation.dart';
import '../mypage/widgets/mypage_list_item.dart';
import 'complete/pass_certification_complete_page.dart';
import 'detail/pass_certification_detail_page.dart';
import 'pass_certification_notifier.dart';

/// 합격 인증 재제출 목록 (Android `PassCertificationScreen.kt`에 대응).
class PassCertificationPage extends ConsumerStatefulWidget {
  const PassCertificationPage({super.key});

  @override
  ConsumerState<PassCertificationPage> createState() =>
      _PassCertificationPageState();
}

class _PassCertificationPageState extends ConsumerState<PassCertificationPage>
    with SinglePushMixin {
  /// 상세에서 제출에 성공하면 완료 화면을 띄우고, [완료]에서 남은 반려 건이
  /// 없다고 하면 마이페이지로 돌아간다.
  Future<void> _openDetail(int registrationId) async {
    final submitted = await pushOnce<bool>(
      PassCertificationDetailPage(registrationId: registrationId),
    );
    if (!mounted) return;
    if (submitted == true) {
      ref
          .read(passCertificationProvider.notifier)
          .removeCertification(registrationId);
      final goToMyPage = await pushOnce<bool>(
        const PassCertificationCompletePage(),
      );
      if (!mounted) return;
      if (goToMyPage == true) {
        Navigator.of(context).pop();
        return;
      }
    }
    ref.read(passCertificationProvider.notifier).getRejectedCertifications();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passCertificationProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HapHapTextTopBar(
              text: '합격 인증 재제출',
              onBackClick: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                '반려된 합격 인증 내역이에요.\n내용을 확인한 후 다시 제출해 주세요.',
                style: AppTextStyles.bodySemiBold13.copyWith(
                  color: AppColors.gray400,
                ),
              ),
            ),
            Expanded(
              child: HapHapPullRefresh(
                onRefresh: ref
                    .read(passCertificationProvider.notifier)
                    .getRejectedCertifications,
                hasScrollable: !state.isError,
                child: state.isError
                    ? const HapHapErrorView(topPadding: 100)
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          12 + MediaQuery.paddingOf(context).bottom,
                        ),
                        itemCount: state.certifications.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final item = state.certifications[index];
                          return MyPageListItem(
                            key: ValueKey(item.id),
                            imageUrl: item.imageUrl,
                            companyName: item.companyName,
                            chipText: item.stageName,
                            title: item.title,
                            trailing: const MyPageListArrow(),
                            onItemClick: () => _openDetail(item.id),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
