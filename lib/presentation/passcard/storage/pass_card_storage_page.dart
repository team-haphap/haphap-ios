import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/empty/register_empty.dart';
import '../../../core/widgets/error/haphap_error_view.dart';
import '../../../core/widgets/haphap_nav_bar.dart';
import '../../../core/widgets/topbar/haphap_text_top_bar.dart';
import '../../mypage/mypage_navigation.dart';
import '../../mypage/widgets/mypage_list_item.dart';
import '../detail/pass_card_detail_page.dart';
import 'pass_card_storage_notifier.dart';

/// 합격카드 보관함 (Android `PassCardStorageScreen.kt`에 대응).
class PassCardStoragePage extends ConsumerStatefulWidget {
  const PassCardStoragePage({super.key});

  @override
  ConsumerState<PassCardStoragePage> createState() =>
      _PassCardStoragePageState();
}

class _PassCardStoragePageState extends ConsumerState<PassCardStoragePage>
    with SinglePushMixin {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passCardStorageProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HapHapTextTopBar(
              text: '합격카드 보관함',
              onBackClick: () => Navigator.of(context).maybePop(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                '합격카드를 모았어요. 언제든 꺼내볼 수 있어요.',
                style: AppTextStyles.bodySemiBold13.copyWith(
                  color: AppColors.gray400,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: state.isError
                  ? const HapHapErrorView(topPadding: 100)
                  : state.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 101 + 20),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: RegisterEmpty(
                          title: '등록된 합격이 없어요.',
                          description: '를 통해 합격 결과를 공유해보세요!',
                          spacing: 6 + 8,
                          onRegisterClick: () =>
                              goToMainTab(context, AppNavTab.register),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        0,
                        20,
                        12 + MediaQuery.paddingOf(context).bottom,
                      ),
                      itemCount: state.passCards.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final card = state.passCards[index];
                        return MyPageListItem(
                          key: ValueKey(card.id),
                          imageUrl: card.imageUrl,
                          companyName: card.companyName,
                          chipText: card.category,
                          title: card.title,
                          trailing: const MyPageListArrow(),
                          onItemClick: () => pushOnce<void>(
                            PassCardDetailPage(
                              registrationId: card.id,
                              selectFirstStage: true,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
