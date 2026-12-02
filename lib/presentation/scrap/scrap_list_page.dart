import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/error/haphap_error_view.dart';
import '../../core/widgets/refresh/haphap_pull_refresh.dart';
import '../../core/widgets/topbar/haphap_text_top_bar.dart';
import '../jobdetail/job_detail_page.dart';
import '../mypage/mypage_navigation.dart';
import '../mypage/widgets/mypage_list_item.dart';
import 'scrap_list_notifier.dart';

/// 내가 찜한 공고 (Android `ScrapListScreen.kt`에 대응).
class ScrapListPage extends ConsumerStatefulWidget {
  const ScrapListPage({super.key});

  @override
  ConsumerState<ScrapListPage> createState() => _ScrapListPageState();
}

class _ScrapListPageState extends ConsumerState<ScrapListPage>
    with SinglePushMixin {
  /// 공고 상세에서 돌아오면 다시 불러온다(Android `ON_RESUME`).
  Future<void> _openDetail(int postingId) async {
    await pushOnce<void>(JobDetailPage(postingId: postingId));
    if (mounted) ref.read(scrapListProvider.notifier).getScraps();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scrapListProvider);
    final notifier = ref.read(scrapListProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HapHapTextTopBar(
              text: '내가 찜한 공고',
              onBackClick: () => Navigator.of(context).maybePop(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                '내가 찜한 공고에요',
                style: AppTextStyles.bodySemiBold13.copyWith(
                  color: AppColors.gray400,
                ),
              ),
            ),
            Expanded(
              child: HapHapPullRefresh(
                onRefresh: notifier.getScraps,
                hasScrollable: !state.isError && !state.isEmpty,
                child: state.isError
                    ? const HapHapErrorView(topPadding: 100)
                    : state.isEmpty
                    ? Center(
                        child: Text(
                          '찜한 공고가 아직 없어요',
                          style: AppTextStyles.captionSemiBold12.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          12 + MediaQuery.paddingOf(context).bottom,
                        ),
                        itemCount: state.scrapList.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final scrap = state.scrapList[index];
                          return MyPageListItem(
                            key: ValueKey(scrap.postingId),
                            imageUrl: scrap.logoImageUrl,
                            companyName: scrap.companyName,
                            chipText: scrap.category,
                            title: scrap.title,
                            onItemClick: () => _openDetail(scrap.postingId),
                            trailing: ScrapHeartButton(
                              isScrapped: scrap.isScrapped,
                              onClick: () =>
                                  notifier.onScrapClick(scrap.postingId),
                            ),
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
