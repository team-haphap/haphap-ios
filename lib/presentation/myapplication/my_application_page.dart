import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/chip/haphap_filter_chip.dart';
import '../../core/widgets/refresh/haphap_pull_refresh.dart';
import '../../core/widgets/empty/register_empty.dart';
import '../../core/widgets/error/haphap_error_view.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../../core/widgets/topbar/haphap_text_top_bar.dart';
import '../jobdetail/job_detail_page.dart';
import '../mypage/mypage_navigation.dart';
import 'my_application_notifier.dart';
import 'widgets/my_application_card_item.dart';

/// 내 지원 내역 전체보기 (Android `MyApplicationScreen.kt`에 대응).
/// 제목·안내 문구·필터는 위에 고정되고 목록만 스크롤된다.
class MyApplicationPage extends ConsumerStatefulWidget {
  const MyApplicationPage({super.key});

  @override
  ConsumerState<MyApplicationPage> createState() => _MyApplicationPageState();
}

class _MyApplicationPageState extends ConsumerState<MyApplicationPage>
    with SinglePushMixin {
  Future<void> _openDetail(int postingId) async {
    await pushOnce<void>(JobDetailPage(postingId: postingId));
    if (mounted) ref.read(myApplicationProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myApplicationProvider);
    final notifier = ref.read(myApplicationProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HapHapTextTopBar(
              text: '내 지원 내역',
              onBackClick: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '결과가 반영된 공고를 모아봤어요.\n전형은 가장 최신 결과로 업데이트돼요.',
                style: AppTextStyles.bodySemiBold13.copyWith(
                  color: AppColors.gray400,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: HapHapPullRefresh(
                onRefresh: notifier.pullToRefresh,
                hasScrollable:
                    !state.isError && state.isListReady && !state.isEmpty,
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          for (final filter
                              in MyApplicationFilterType.values) ...[
                            if (filter != MyApplicationFilterType.values.first)
                              const SizedBox(width: 8),
                            HapHapFilterChip(
                              content: FilterChipTextContent(
                                state.filterLabel(filter),
                              ),
                              isFilterSelected: state.selectedFilters.contains(
                                filter,
                              ),
                              onFilterClick: () =>
                                  notifier.onFilterClick(filter),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: _buildBody(state)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(MyApplicationState state) {
    if (state.isError) return const HapHapErrorView(topPadding: 60);
    // 새 조건의 목록을 받는 동안에는 이전 조건의 공고를 보여주지 않는다.
    if (!state.isListReady) return const SizedBox.shrink();
    if (state.isEmpty) {
      return Column(
        children: [
          const Spacer(flex: 197),
          RegisterEmpty(
            title: '지원한 내역이 없어요.',
            description: '를 통해 지원 내역을 등록해보세요',
            onRegisterClick: () => goToMainTab(context, AppNavTab.register),
          ),
          const Spacer(flex: 318),
        ],
      );
    }
    final list = state.applicationList;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        20,
        6,
        20,
        6 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => MyApplicationCardItem(
        key: ValueKey(list[index].postingId),
        application: list[index],
        onClick: () => _openDetail(list[index].postingId),
      ),
    );
  }
}
