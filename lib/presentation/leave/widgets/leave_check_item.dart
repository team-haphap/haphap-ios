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
    this.etcReasonFocusNode,
    this.readOnly = false,
    this.checked = false,
    this.isEtc = false,
  });

  final String text;
  final ValueChanged<bool> onCheckedChange;
  final TextEditingController etcReasonController;
  final FocusNode? etcReasonFocusNode;
  final bool readOnly;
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
                Expanded(
                  child: Text(
                    text,
                    style: AppTextStyles.bodySemiBold14.copyWith(
                      color: AppColors.gray600,
                    ),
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
                      readOnly: readOnly,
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

/// 기타 사유를 [etcReasonMaxLength]자(앞 공백 제외, 글자 단위)로 제한한다.
///
/// 한도를 넘는 입력을 통째로 막지 않고 끼워 넣은 부분을 남은 칸만큼만 넣는다.
/// 그래서 긴 텍스트를 붙여넣으면 150자까지 들어가고 나머지는 잘린다
/// (QA SET003-1-1). iOS 한글은 자모를 조합하는 동안(composing) 값이 계속
/// 바뀌고 그 사이에 되돌리면 조합이 깨지므로, 조합 중에는 그대로 두고 조합이
/// 끝난 뒤 잘라낸다(`MaxLengthEnforcement.truncateAfterCompositionEnds`와 같은 방식).
class _EtcReasonLengthFormatter extends TextInputFormatter {
  const _EtcReasonLengthFormatter();

  int _countOf(String text) => text.trimLeft().graphemeLength;

  TextEditingValue _truncateEnd(String text) {
    final body = text.trimLeft();
    final leading = text.substring(0, text.length - body.length);
    final truncated =
        leading + body.characters.take(etcReasonMaxLength).toString();
    return TextEditingValue(
      text: truncated,
      selection: TextSelection.collapsed(offset: truncated.length),
    );
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_countOf(newValue.text) <= etcReasonMaxLength) return newValue;
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }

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
        newText.length < before.length + after.length ||
        _countOf(before + after) > etcReasonMaxLength) {
      // 어디에 끼워 넣었는지 모르면(조합이 끝나며 한꺼번에 바뀐 경우 등)
      // 앞에서부터 한도까지만 남긴다.
      return _truncateEnd(newText);
    }
    final inserted = newText.substring(
      before.length,
      newText.length - after.length,
    );

    final room = etcReasonMaxLength - _countOf(before + after);
    final kept = inserted.characters.take(room).toString();
    final text = before + kept + after;
    if (_countOf(text) > etcReasonMaxLength) return _truncateEnd(newText);

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: before.length + kept.length),
    );
  }
}
