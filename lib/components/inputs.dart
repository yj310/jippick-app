import 'package:flutter/material.dart' show InputBorder, InputDecoration, Material, MaterialType, TextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'line_icon.dart';
import 'pressable.dart';

/// Figma `Text Area` — 여러 줄 입력. 글자 수는 "19 / 200"으로 적어요.
///
/// State는 초점(Focused), 값(Filled), `errorText`(Error), `enabled`(Disabled)로 정해져요.
class TextArea extends StatefulWidget {
  const TextArea({
    super.key,
    required this.controller,
    required this.label,
    required this.placeholder,
    required this.helper,
    required this.maxLength,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String placeholder;
  final String helper;
  final int maxLength;

  /// 있으면 Error 상태로 그리고 helper 대신 보여 줘요.
  final String? errorText;
  final bool enabled;
  final bool autofocus;

  static const double fieldMinHeight = 120;

  @override
  State<TextArea> createState() => _TextAreaState();
}

class _TextAreaState extends State<TextArea> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final error = widget.errorText != null;
    final length = widget.controller.text.characters.length;
    final (Color border, double width) = error
        ? (colors.borderDanger, JippickSize.borderWidth15)
        : _focus.hasFocus
        ? (colors.borderStrong, JippickSize.borderWidth15)
        : (colors.borderDefault, JippickSize.borderWidth1);
    final valueStyle = JippickText.bodyM.copyWith(color: widget.enabled ? colors.textPrimary : colors.textDisabled);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: JippickText.labelSStrong.copyWith(color: colors.textSecondary)),
        const SizedBox(height: JippickSize.space6),
        GestureDetector(
          onTap: _focus.requestFocus,
          child: Container(
            constraints: const BoxConstraints(minHeight: TextArea.fieldMinHeight),
            padding: const EdgeInsets.all(JippickSize.space12),
            alignment: Alignment.topLeft,
            decoration: BoxDecoration(
              color: widget.enabled ? colors.bgElevated : colors.bgSubtle,
              borderRadius: BorderRadius.circular(JippickSize.radiusMd),
              border: Border.all(color: border, width: width),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                enabled: widget.enabled,
                autofocus: widget.autofocus,
                minLines: 1,
                maxLines: null,
                style: valueStyle,
                cursorColor: colors.textPrimary,
                decoration: InputDecoration.collapsed(
                  hintText: widget.placeholder,
                  hintStyle: valueStyle.copyWith(color: colors.textTertiary),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: JippickSize.space6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                widget.errorText ?? widget.helper,
                style: JippickText.caption.copyWith(color: error ? colors.textDanger : colors.textTertiary),
              ),
            ),
            const SizedBox(width: JippickSize.space8),
            Text(
              '$length / ${widget.maxLength}',
              style: JippickText.caption.copyWith(color: error ? colors.textDanger : colors.textTertiary),
            ),
          ],
        ),
      ],
    );
  }
}

/// Figma `Search Field` — 한 줄 검색 입력. 값이 있으면 지우기 버튼이 보여요.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.clearLabel,
    this.onChanged,
  });

  final TextEditingController controller;
  final String placeholder;

  /// 지우기 버튼을 화면 낭독이 읽는 이름.
  final String clearLabel;
  final ValueChanged<String>? onChanged;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final focused = _focus.hasFocus;
    final filled = widget.controller.text.isNotEmpty;
    final style = JippickText.bodyM.copyWith(color: colors.textPrimary);

    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Container(
        constraints: const BoxConstraints(minHeight: JippickSize.touchTargetMin),
        padding: const EdgeInsets.only(left: JippickSize.space12),
        decoration: BoxDecoration(
          color: focused ? colors.bgElevated : colors.bgSubtle,
          borderRadius: BorderRadius.circular(JippickSize.radiusMd),
          border: focused ? Border.all(color: colors.borderStrong, width: JippickSize.borderWidth15) : null,
        ),
        child: Row(
          children: [
            LineIcon(JippickIcons.search, size: JippickSize.iconSize20, color: colors.iconSecondary),
            const SizedBox(width: JippickSize.space8),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  onChanged: widget.onChanged,
                  maxLines: 1,
                  textInputAction: TextInputAction.search,
                  inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
                  style: style,
                  cursorColor: colors.textPrimary,
                  decoration: InputDecoration.collapsed(
                    hintText: widget.placeholder,
                    hintStyle: style.copyWith(color: colors.textTertiary),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            if (filled)
              Pressable(
                onTap: () {
                  widget.controller.clear();
                  widget.onChanged?.call('');
                },
                semanticLabel: widget.clearLabel,
                // 테두리가 생겨도 필드 높이가 44를 넘지 않게, 보이는 높이는 40이에요.
                builder: (context, pressed) => SizedBox(
                  width: JippickSize.touchTargetMin,
                  height: JippickSize.space40,
                  child: Center(
                    child: Container(
                      width: JippickSize.space20,
                      height: JippickSize.space20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: colors.bgMuted, shape: BoxShape.circle),
                      child: LineIcon(JippickIcons.close, size: JippickSize.iconSize12, color: colors.iconSecondary),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: JippickSize.space12),
          ],
        ),
      ),
    );
  }
}

/// Figma `Segmented Control` — 같은 목록을 2~3가지로 나눠 보는 전환.
class SegmentedControl extends StatelessWidget {
  const SegmentedControl({super.key, required this.segments, required this.selected, required this.onSelect})
    : assert(segments.length == 2 || segments.length == 3);

  final List<String> segments;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(JippickSize.space4),
      decoration: BoxDecoration(
        color: context.colors.bgSubtle,
        borderRadius: BorderRadius.circular(JippickSize.radiusMd),
      ),
      child: Row(
        children: [
          for (final (i, label) in segments.indexed) ...[
            if (i > 0) const SizedBox(width: JippickSize.space4),
            Expanded(
              child: Segment(label: label, selected: i == selected, onTap: () => onSelect(i)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Figma `Segment` — Segmented Control의 칸 하나.
class Segment extends StatelessWidget {
  const Segment({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  static const double _height = 36;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      selected: selected,
      builder: (context, pressed) => AnimatedContainer(
        duration: JippickMotion.motionDurationFast,
        constraints: const BoxConstraints(minHeight: _height),
        padding: const EdgeInsets.symmetric(horizontal: JippickSize.space12),
        decoration: BoxDecoration(
          color: selected ? colors.bgElevated : null,
          borderRadius: BorderRadius.circular(JippickSize.radiusSm),
          boxShadow: selected ? const [JippickShadow.shadowSm] : null,
        ),
        child: Center(
          heightFactor: 1,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: JippickText.labelM.copyWith(color: selected ? colors.textPrimary : colors.textSecondary),
          ),
        ),
      ),
    );
  }
}
