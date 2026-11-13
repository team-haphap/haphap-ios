import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/extensions/string_ext.dart';
import '../../../core/widgets/textfield/haphap_basic_text_field.dart';

/// 탈퇴 [기타] 사유 최대 글자 수(앞 공백 제외).
const etcReasonMaxLength = 150;

/// Android `LeaveCheckItem.kt`에 대응. [isEtc]이고 선택된 상태면 사유 입력란을
/// 함께 보여준다.
class LeaveCheckItem extends StatelessWidget {
  const LeaveCheckItem({
    super.key,
    required this.text,
    required this.onCheckedChange,
    required this.etcReasonController,
    this.checked = false,
    this.isEtc = false,
  });

  final String text;
  final ValueChanged<bool> onCheckedChange;
  final TextEditingController etcReasonController;
  final bool checked;
  final bool isEtc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoRippleClickable(
            onTap: () => onCheckedChange(!checked),
            child: Row(
              children: [
                SvgPicture.asset(
                  checked
                      ? 'assets/icons/register/icn_check_list_selected_24.svg'
                      : 'assets/icons/register/icn_check_list_default_24.svg',
                  width: 24,
                  height: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: AppTextStyles.bodySemiBold14.copyWith(
                    color: AppColors.gray600,
                  ),
                ),
              ],
            ),
          ),
          if (isEtc && checked) ...[
            const SizedBox(height: 12),
            Container(
              // Android `heightIn(min = 103.dp, max = 159.dp)` — 공백/줄바꿈을
              // 계속 입력해도 입력란이 끝없이 늘어나지 않고 안에서 스크롤된다.
              constraints: const BoxConstraints(minHeight: 103, maxHeight: 159),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: HapHapBasicTextField(
                      controller: etcReasonController,
                      textColor: AppColors.gray500,
                      textStyle: AppTextStyles.captionRegular11,
                      placeholder: '최대 150자까지 입력이 가능해요.',
                      placeholderColor: AppColors.gray300,
                      placeholderStyle: AppTextStyles.captionRegular11,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      inputFormatters: const [_EtcReasonLengthFormatter()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: etcReasonController,
                      builder: (context, value, _) => Text(
                        '${value.text.trimLeft().graphemeLength.clamp(0, etcReasonMaxLength)}/$etcReasonMaxLength',
                        style: AppTextStyles.captionRegular11.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 앞쪽 공백을 뺀 글자 수가 [etcReasonMaxLength]를 넘지 않게 자른다.
///
/// iOS 한글 입력은 자모를 조합하는 동안(composing) 값이 계속 바뀌는데, 그 사이에
/// 입력을 되돌리면 조합이 깨진다. 그래서 조합 중에는 그대로 두고, 조합이 끝난 뒤
/// 넘친 만큼만 잘라낸다(Flutter `MaxLengthEnforcement.truncateAfterCompositionEnds`와 같은 방식).
class _EtcReasonLengthFormatter extends TextInputFormatter {
  const _EtcReasonLengthFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final body = text.trimLeft();
    if (body.graphemeLength <= etcReasonMaxLength) return newValue;
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }

    final leading = text.substring(0, text.length - body.length);
    final truncated =
        leading + body.characters.take(etcReasonMaxLength).toString();
    return TextEditingValue(
      text: truncated,
      selection: TextSelection.collapsed(offset: truncated.length),
    );
  }
}
