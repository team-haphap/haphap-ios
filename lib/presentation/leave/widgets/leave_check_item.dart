import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/extensions/string_ext.dart';
import '../../../core/widgets/textfield/haphap_basic_text_field.dart';

const _etcReasonMaxLength = 150;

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
              constraints: const BoxConstraints(minHeight: 103),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  HapHapBasicTextField(
                    controller: etcReasonController,
                    textColor: AppColors.gray500,
                    textStyle: AppTextStyles.captionRegular11,
                    placeholder: '최대 150자까지 입력이 가능해요.',
                    placeholderColor: AppColors.gray300,
                    placeholderStyle: AppTextStyles.captionRegular11,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    inputFormatters: [
                      TextInputFormatter.withFunction(
                        (oldValue, newValue) =>
                            newValue.text.trimLeft().graphemeLength >
                                _etcReasonMaxLength
                            ? oldValue
                            : newValue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: etcReasonController,
                      builder: (context, value, _) => Text(
                        '${value.text.trimLeft().graphemeLength}/$_etcReasonMaxLength',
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
