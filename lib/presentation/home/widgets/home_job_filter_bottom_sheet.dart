import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/type/button_type.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/chip/haphap_filter_chip.dart';
import '../../../domain/entity/home/job_category.dart';

/// 홈 [지금 많이 보는 공고] 필터 아이콘 → '직군 선택' 바텀시트
/// (디자인 bottom_sheet/job_filter).
///
/// 적용하면 고른 직군을 돌려주고(비어 있으면 '전체'), 닫기·바깥 탭이면 null.
/// 선택 규칙은 칩 목록과 같다(화면설계서 7-1): '전체'는 단독, 나머지는 중복
/// 선택 가능, 최소 1개는 선택.
Future<Set<JobCategory>?> showHomeJobFilterBottomSheet(
  BuildContext context, {
  required Set<JobCategory> initial,
}) {
  return showModalBottomSheet<Set<JobCategory>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.dim20,
    builder: (_) => HomeJobFilterBottomSheet(initial: initial),
  );
}

class HomeJobFilterBottomSheet extends StatefulWidget {
  const HomeJobFilterBottomSheet({super.key, required this.initial});

  final Set<JobCategory> initial;

  @override
  State<HomeJobFilterBottomSheet> createState() =>
      _HomeJobFilterBottomSheetState();
}

class _HomeJobFilterBottomSheetState extends State<HomeJobFilterBottomSheet> {
  late Set<JobCategory> _selected = {...widget.initial};

  void _toggle(String label) =>
      setState(() => _selected = toggleJobCategorySelection(_selected, label));

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD9DCE1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // 작은 화면·큰 글자에서도 아래 버튼이 가려지지 않게 위쪽만 스크롤.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '직군 선택',
                                style: AppTextStyles.subtitleBold20.copyWith(
                                  color: AppColors.gray700,
                                ),
                              ),
                            ),
                            // 보이는 아이콘은 24, 누르는 영역은 왼쪽·위아래로 넓힌다.
                            NoRippleClickable(
                              onTap: () => Navigator.of(context).pop(),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(16, 2, 0, 2),
                                child: SvgPicture.asset(
                                  'assets/icons/common/icn_close_24.svg',
                                  width: 24,
                                  height: 24,
                                  semanticsLabel: '닫기',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '관심 직군의 공고만 모아볼 수 있어요',
                                style: AppTextStyles.bodyMedium14.copyWith(
                                  color: AppColors.gray500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sub100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '중복 선택',
                                style: AppTextStyles.captionRegular11.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 16 / 11,
                                  color: AppColors.primary100,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: [
                        HapHapFilterChip(
                          content: const FilterChipTextContent(
                            jobCategoryAllLabel,
                          ),
                          isFilterSelected: _selected.isEmpty,
                          onFilterClick: () => _toggle(jobCategoryAllLabel),
                        ),
                        for (final category in JobCategory.values)
                          HapHapFilterChip(
                            content: FilterChipTextContent(category.label),
                            isFilterSelected: _selected.contains(category),
                            onFilterClick: () => _toggle(category.label),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.gray100),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              4 + (bottomInset > 0 ? bottomInset : 16),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 104,
                  child: HapHapBasicButton(
                    text: '초기화',
                    textStyle: AppTextStyles.bodyBold18,
                    colorType: const HapHapButtonTypeCancel(),
                    onClick: () => setState(() => _selected = const {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: HapHapBasicButton(
                    text: '적용하기',
                    textStyle: AppTextStyles.bodyBold18,
                    colorType: const HapHapButtonTypePrimary(),
                    onClick: () => Navigator.of(context).pop(_selected),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
