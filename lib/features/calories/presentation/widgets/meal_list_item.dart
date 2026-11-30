import 'package:cal_scanner/core/extensions/capital_first_extension.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../domain/entities/food.dart';

class MealListItem extends StatelessWidget {
  final Food meal; final String timeAgo;
  const MealListItem({super.key, required this.meal, required this.timeAgo});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassSurface(padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h), borderRadius: 20, blur: 12,
      child: Row(children: [
        Container(width: 46, height: 46, decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: .10), borderRadius: BorderRadius.circular(15)),
          child: Icon(Icons.restaurant_rounded, color: theme.colorScheme.primary)),
        SizedBox(width: 13.w),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(meal.name.capitalizeFirst(), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 14.sp)),
          SizedBox(height: 5.h),
          Text(timeAgo, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ])),
        SizedBox(width: 8.w),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(meal.calories.toStringAsFixed(0), style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFFE98A38), fontWeight: FontWeight.w800)),
          Text('kcal', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ]),
        Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
      ]),
    );
  }
}
