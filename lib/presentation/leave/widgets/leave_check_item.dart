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
    this.etcReasonFocusNode,
    this.checked = false,
    this.isEtc = false,
  });

  final String text;
  final ValueChanged<bool> onCheckedChange;
  final TextEditingController etcReasonController;
  final FocusNode? etcReasonFocusNode;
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
                    focusNode: etcReasonFocusNode,
                    textColor: AppColors.gray500,
                    textStyle: AppTextStyles.captionRegular11,
                    placeholder: '최대 150자까지 입력이 가능해요.',
                    placeholderColor: AppColors.gray300,
                    placeholderStyle: AppTextStyles.captionRegular11,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    inputFormatters: const [_EtcReasonLengthFormatter()],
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

/// 기타 사유를 [_etcReasonMaxLength]자(앞 공백 제외, 글자 단위)로 제한한다.
///
/// 한도를 넘는 입력을 통째로 막지 않고 남은 칸만큼만 넣는다. 그래서 긴
/// 텍스트를 붙여넣으면 150자까지 들어가고 나머지는 잘린다(QA SET003-1-1).
class _EtcReasonLengthFormatter extends TextInputFormatter {
  const _EtcReasonLengthFormatter();

  int _countOf(String text) => text.trimLeft().graphemeLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_countOf(newValue.text) <= _etcReasonMaxLength) return newValue;

    final oldText = oldValue.text;
    final newText = newValue.text;
    // 커서가 아직 없으면 끝에 이어 붙인 것으로 본다.
    final selection = oldValue.selection.isValid
        ? oldValue.selection
        : TextSelection.collapsed(offset: oldText.length);

    // 기존 선택 영역이 새 텍스트로 바뀐 것으로 보고 끼워 넣은 부분을 찾는다.
    final before = oldText.substring(0, selection.start);
    final after = oldText.substring(selection.end);
    if (!newText.startsWith(before) ||
        !newText.endsWith(after) ||
        newText.length < before.length + after.length) {
      return oldValue;
    }
    final inserted = newText.substring(
      before.length,
      newText.length - after.length,
    );

    final room = _etcReasonMaxLength - _countOf(before + after);
    if (room <= 0) return oldValue;
    final kept = inserted.characters.take(room).toString();
    final text = before + kept + after;
    if (_countOf(text) > _etcReasonMaxLength) return oldValue;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: before.length + kept.length),
    );
  }
}
