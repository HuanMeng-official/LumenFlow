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
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            decoration: SwiftShape.decoration(
              radius: 10,
              color: SwiftColors.fillSoft(context),
              side: BorderSide(
                color: _focused
                    ? SwiftColors.accentBorder(context)
                    : SwiftColors.hairline(context),
                width: _focused ? 1.2 : 0.5,
              ),
            ),
            child: CupertinoTextField(
              focusNode: _focusNode,
              controller: widget.controller,
              placeholder: widget.placeholder,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              maxLines: widget.obscureText ? 1 : widget.maxLines,
              onChanged: widget.onChanged,
              cursorColor: SwiftColors.accent(context),
              style: SwiftTypography.body(context).copyWith(
                fontSize: 15,
                height: 1.35,
              ),
              placeholderStyle: SwiftTypography.body(
                context,
                color: SwiftColors.labelTertiary(context),
              ).copyWith(fontSize: 15, height: 1.35),
              suffix: widget.showVisibilityToggle
                  ? Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: SwiftButton(
                        icon: widget.obscureText
                            ? CupertinoIcons.eye
                            : CupertinoIcons.eye_slash,
                        iconSize: 17,
                        compact: true,
                        tintColor: SwiftColors.labelSecondary(context),
                        onPressed: widget.onVisibilityToggle,
                      ),
                    )
                  : null,
              decoration: const BoxDecoration(
                color: CupertinoColors.transparent,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            ),
          ),
        ],
      ),
    );
  }
}
