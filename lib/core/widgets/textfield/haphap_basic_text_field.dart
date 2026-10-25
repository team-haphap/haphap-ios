import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 텍스트 입력을 위한 기본 텍스트 필드 컴포넌트. 장식이 없는 순수 입력
/// 영역을 제공하며, 다른 TextField UI 컴포넌트에서 입력 영역으로 함께
/// 쓰인다(예: [HapHapSearchTextField]).
class HapHapBasicTextField extends StatefulWidget {
  const HapHapBasicTextField({
    super.key,
    required this.controller,
    required this.textColor,
    required this.textStyle,
    required this.placeholder,
    required this.placeholderColor,
    required this.placeholderStyle,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.maxLines = 1,
    this.cursorColor,
    this.suffix,
    this.focusNode,
    this.inputFormatters,
    this.onChanged,
  });

  final TextEditingController controller;
  final Color textColor;
  final TextStyle textStyle;
  final String placeholder;
  final Color placeholderColor;
  final TextStyle placeholderStyle;
  final bool enabled;
  final bool readOnly;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines;
  final Color? cursorColor;

  /// 텍스트 필드 우측 끝에 배치될 추가 요소(아이콘, 버튼 등).
  final Widget? suffix;
  final FocusNode? focusNode;

  /// Android `InputTransformation`에 대응 — 입력 제한 등에 쓴다.
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  State<HapHapBasicTextField> createState() => _HapHapBasicTextFieldState();
}

class _HapHapBasicTextFieldState extends State<HapHapBasicTextField> {
  FocusNode? _internalFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant HapHapBasicTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _onFocusChanged,
      );
      _focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onSubmitted: widget.onSubmitted,
            onChanged: widget.onChanged,
            inputFormatters: widget.inputFormatters,
            maxLines: widget.maxLines,
            style: widget.textStyle.copyWith(color: widget.textColor),
            cursorColor: widget.cursorColor ?? widget.textColor,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              // Android처럼 포커스가 있으면 비어 있어도 placeholder를 숨긴다.
              hintText: _focusNode.hasFocus ? null : widget.placeholder,
              hintStyle: widget.placeholderStyle.copyWith(
                color: widget.placeholderColor,
              ),
            ),
          ),
        ),
        ?widget.suffix,
      ],
    );
  }
}
