import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class MacroIndicator extends StatelessWidget {
  final String label; final double value; final double goal; final Color color;
  const MacroIndicator({super.key, required this.label, required this.value, required this.goal, required this.color});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safeGoal = goal <= 0 ? 1.0 : goal;
    return Expanded(child: Column(children: [
      Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      SizedBox(height: 7.h),
      LinearPercentIndicator(width: 76.w, lineHeight: 7, percent: (value / safeGoal).clamp(0.0, 1.0),
        backgroundColor: theme.colorScheme.onSurface.withValues(alpha: .08), progressColor: color,
        padding: EdgeInsets.zero, barRadius: const Radius.circular(8)),
      SizedBox(height: 6.h),
      Text(value.toInt().toString() + '/' + goal.toInt().toString() + 'g', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
    ]));
  }
}
