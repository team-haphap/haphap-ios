import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../type/pass_result_status_button.dart';
import '../widgets/register_pass_result_confirm.dart';
import '../widgets/register_result_confirm.dart';
import '../widgets/register_tnc.dart';

/// STEP 5 입력 정보 확인. Android `RegisterConfirmSection.kt`에 대응.
class RegisterConfirmSection extends StatelessWidget {
  const RegisterConfirmSection({
    super.key,
    required this.recruitName,
    required this.recruitProcess,
    required this.selectedResult,
    required this.contactDate,
    required this.contactTime,
    required this.proofImagePaths,
    required this.isAlarmAgreed,
    required this.onAlarmAgreeToggled,
    required this.isTermAgreed,
    required this.onTermAgreeToggled,
    required this.onInquiryClick,
  });

  final String recruitName;
  final String recruitProcess;
  final PassResultStatusButton? selectedResult;

  /// "yyyy-MM-dd" 형식.
  final String? contactDate;

  /// "HH:mm" 형식.
  final String? contactTime;

  /// 업로드가 끝난 합격 인증 이미지(합격일 때만 1~3장).
  final List<String> proofImagePaths;
  final bool isAlarmAgreed;
  final ValueChanged<bool> onAlarmAgreeToggled;
  final bool isTermAgreed;
  final ValueChanged<bool> onTermAgreeToggled;
  final VoidCallback onInquiryClick;

  @override
  Widget build(BuildContext context) {
    final isDontKnow = selectedResult == PassResultStatusButton.dontKnow;
    final date = contactDate == null ? null : DateTime.tryParse(contactDate!);
    final dateText = isDontKnow || date == null
        ? null
        : '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';

    String? timeText;
    if (!isDontKnow && contactTime != null) {
      final parts = contactTime!.split(':');
      if (parts.length >= 2) {
        timeText = '${parts[0].padLeft(2, '0')}시 ${parts[1].padLeft(2, '0')}분';
      }
    }
    final showProof =
        selectedResult == PassResultStatusButton.pass &&
        proofImagePaths.isNotEmpty;

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                const _Title('입력한 정보를 확인해 주세요'),
                RegisterResultConfirm(
                  recruitName: recruitName,
                  recruitProcess: recruitProcess,
                ),
                const SizedBox(height: 36),
                _Title(isDontKnow ? '결과' : '날짜 및 결과'),
                if (dateText != null && timeText != null) ...[
                  Row(
                    children: [
                      Expanded(child: _ConfirmInfoBox(text: dateText)),
                      const SizedBox(width: 12),
                      Expanded(child: _ConfirmInfoBox(text: timeText)),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                RegisterPassResultConfirm(
                  status: (selectedResult ?? PassResultStatusButton.dontKnow)
                      .toPassResultType(),
                ),
                if (showProof) ...[
                  const SizedBox(height: 36),
                  const _Title('합격 인증'),
                  _ProofPreview(paths: proofImagePaths),
                ],
                const Spacer(),
                const SizedBox(height: 24),
                RegisterTnC(
                  isNecessary: true,
                  contextText: '등록이 완료되면 결과를 수정하거나 삭제할 수 없어요. 변경이 필요한 경우',
                  linkText: '문의하기',
                  textAfterLink: '를 이용해주세요.',
                  onLinkClick: onInquiryClick,
                  checked: isTermAgreed,
                  onCheckedChange: onTermAgreeToggled,
                ),
                const SizedBox(height: 8),
                RegisterTnC(
                  isNecessary: false,
                  contextText: '선택한 공고에 대한 알림을 받고 싶어요.',
                  checked: isAlarmAgreed,
                  onCheckedChange: onAlarmAgreeToggled,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        text,
        style: AppTextStyles.bodyBold18.copyWith(color: AppColors.gray800),
      ),
    );
  }
}

/// 이미지 수에 따라 1장(전체 폭) / 2장 / 3장으로 나눠 보여준다(높이 101).
class _ProofPreview extends StatelessWidget {
  const _ProofPreview({required this.paths});

  final List<String> paths;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 101,
      child: Row(
        children: [
          for (var i = 0; i < paths.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.gray200),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Image.file(
                  File(paths[i]),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  cacheWidth: 960,
                  errorBuilder: (_, _, _) =>
                      const ColoredBox(color: AppColors.gray100),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConfirmInfoBox extends StatelessWidget {
  const _ConfirmInfoBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodySemiBold14.copyWith(color: AppColors.gray600),
      ),
    );
  }
}
