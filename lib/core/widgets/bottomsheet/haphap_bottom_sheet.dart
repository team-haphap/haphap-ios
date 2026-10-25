import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../type/button_type.dart';
import '../button/haphap_basic_button.dart';
import 'haphap_picker.dart';

/// HapHap 공용 휠 피커 바텀시트.
///
/// [content]는 [HapHapPicker] 휠들을 나열한 `Row`. 안드로이드판과 달리
/// Flutter의 휠은 높이를 미리 고정값([itemExtent])으로 받기 때문에
/// 런타임 측정 콜백 없이 그 값으로 가운데 강조 배경 높이를 맞춘다.
///
/// 바깥 영역 탭이나 시스템 뒤로가기로 닫히면(취소 처리) `null`을 반환하고,
/// [showHapHapBottomSheet]를 통해 열렸다면 "확인" 시 반환값이 전달된다.
class HapHapBottomSheet extends StatelessWidget {
  const HapHapBottomSheet({
    super.key,
    required this.content,
    required this.onCancel,
    required this.onConfirm,
    this.itemExtent = kPickerItemExtent,
  });

  final Widget content;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final double itemExtent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: itemExtent,
                    decoration: BoxDecoration(
                      color: AppColors.gray100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  content,
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: HapHapBasicButton(
                      text: '취소',
                      textStyle: AppTextStyles.bodyBold18,
                      colorType: const HapHapButtonTypeCancel(),
                      onClick: onCancel,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: HapHapBasicButton(
                      text: '확인',
                      textStyle: AppTextStyles.bodyBold18,
                      colorType: const HapHapButtonTypePrimary(),
                      onClick: onConfirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [HapHapBottomSheet]를 모달로 띄운다.
///
/// 안드로이드판과 동일하게 드래그로는 닫히지 않고(바깥 탭 / 뒤로가기만
/// 가능), 그렇게 닫히면 취소로 취급되어 `null`이 반환된다.
Future<T?> showHapHapBottomSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext context) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isDismissible: true,
    enableDrag: false,
    barrierColor: AppColors.dim20,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: builder,
  );
}
