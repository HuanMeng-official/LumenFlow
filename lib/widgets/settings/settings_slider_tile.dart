import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';

/// 设置页面滑块组件（采用 `SwiftSlider` 物理拖拽滑块与等宽数字数值徽标）。
class SettingsSliderTile extends StatelessWidget {
  final String title;
  final double value;
  final String? subtitle;
  final double min;
  final double max;
  final int? divisions;
  final String valueSuffix;
  final int decimalPlaces;
  final bool showValueInRow;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  const SettingsSliderTile({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.min,
    required this.max,
    this.divisions,
    this.valueSuffix = '',
    this.decimalPlaces = 1,
    this.showValueInRow = false,
    required this.onChanged,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    final valueText = '${value.toStringAsFixed(decimalPlaces)}$valueSuffix';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: SwiftTypography.body(context).copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    height: 1.32,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: SwiftShape.decoration(
                  radius: 7,
                  color: SwiftColors.accentFill(context),
                ),
                child: Text(
                  valueText,
                  style: SwiftTypography.caption(
                    context,
                    color: SwiftColors.accent(context),
                    tabularFigures: true,
                  ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: SwiftTypography.footnote(context).copyWith(fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 10),
          SwiftSlider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ],
      ),
    );
  }
}
