import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 设置页面输入框组件（超椭圆输入底衬 + 语义聚焦边环 + SwiftButton 辅助操作）。
class SettingsInputTile extends StatefulWidget {
  final String title;
  final TextEditingController controller;
  final String placeholder;
  final String? subtitle;
  final bool obscureText;
  final bool showVisibilityToggle;
  final bool showHelpButton;
  final TextInputType? keyboardType;
  final VoidCallback? onVisibilityToggle;
  final VoidCallback? onHelpPressed;
  final int? maxLines;
  final ValueChanged<String>? onChanged;

  const SettingsInputTile({
    super.key,
    required this.title,
    required this.controller,
    required this.placeholder,
    this.subtitle,
    this.obscureText = false,
    this.showVisibilityToggle = false,
    this.showHelpButton = false,
    this.keyboardType,
    this.onVisibilityToggle,
    this.onHelpPressed,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  State<SettingsInputTile> createState() => _SettingsInputTileState();
}

class _SettingsInputTileState extends State<SettingsInputTile> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: SwiftTypography.body(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.28,
                  ),
                ),
              ),
              if (widget.showHelpButton)
                SwiftButton(
                  icon: CupertinoIcons.question_circle,
                  iconSize: 17,
                  compact: true,
                  padding: const EdgeInsets.all(3),
                  tintColor: SwiftColors.accent(context),
                  onPressed: widget.onHelpPressed,
                ),
            ],
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 3),
            Text(
              widget.subtitle!,
              style: SwiftTypography.footnote(context).copyWith(fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 8),
          SwiftTextField(
            focusNode: _focusNode,
            controller: widget.controller,
            placeholder: widget.placeholder,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            onChanged: widget.onChanged,
            radius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            suffixIcon: widget.showVisibilityToggle
                ? Icon(
                    widget.obscureText
                        ? CupertinoIcons.eye
                        : CupertinoIcons.eye_slash,
                    size: 17,
                    color: SwiftColors.labelSecondary(context),
                  )
                : null,
            onSuffixTap: widget.onVisibilityToggle,
          ),
        ],
      ),
    );
  }
}
