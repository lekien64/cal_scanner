import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../onboarding/data/local/preference_manager.dart';
import '../../../onboarding/data/models/user_data.dart';
import 'macro_indicator.dart';

class DailyTracker extends StatefulWidget {
  final double calories, protein, carbs, fat;
  const DailyTracker({super.key, required this.calories, required this.protein, required this.carbs, required this.fat});
  @override
  State<DailyTracker> createState() => _DailyTrackerState();
}
class _DailyTrackerState extends State<DailyTracker> {
  UserData? userData;
  @override
  void initState() { super.initState(); _loadUserData(); }
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = PreferenceManager(prefs).getUserData();
    if (mounted) setState(() => userData = data);
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = userData?.estimatedCalories.toDouble() ?? 2000.0;
    final remaining = (target - widget.calories).clamp(0.0, target);
    return Padding(padding: EdgeInsets.symmetric(horizontal: 18.w), child: GlassSurface(
      padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 18.h), borderRadius: 30,
      child: Column(children: [
        Row(children: [
          Icon(Icons.local_fire_department_rounded, color: const Color(0xFFE98A38), size: 20.sp),
          const SizedBox(width: 7),
          Text('NĂNG LƯỢNG HÔM NAY', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurfaceVariant)),
        ]),
        SizedBox(height: 16.h),
        CircularPercentIndicator(
          animation: true, animationDuration: 700,
          backgroundColor: theme.colorScheme.onSurface.withValues(alpha: .08),
          radius: 86.sp, lineWidth: 13, circularStrokeCap: CircularStrokeCap.round,
          percent: (widget.calories / target).clamp(0.0, 1.0),
          center: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(widget.calories.toInt().toString(), style: AppTypography.displayLarge.copyWith(color: theme.colorScheme.onSurface, fontSize: 38.sp)),
            Text('kcal đã nạp', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ]),
          progressColor: const Color(0xFFE98A38),
        ),
        SizedBox(height: 10.h),
        Text(remaining.toInt().toString() + ' kcal còn lại', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
        SizedBox(height: 22.h),
        Divider(color: theme.colorScheme.outlineVariant.withValues(alpha: .5)),
        SizedBox(height: 14.h),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          MacroIndicator(label: 'Đạm', value: widget.protein, goal: (userData?.proteinGoal ?? 0).toDouble(), color: const Color(0xFF4D91C8)),
          MacroIndicator(label: 'Béo', value: widget.fat, goal: (userData?.fatGoal ?? 0).toDouble(), color: const Color(0xFFE98A38)),
          MacroIndicator(label: 'Tinh bột', value: widget.carbs, goal: (userData?.carbsGoal ?? 0).toDouble(), color: const Color(0xFF6D9B72)),
        ]),
      ]),
    ));
  }
}
