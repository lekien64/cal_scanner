import 'package:cal_scanner/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:cal_scanner/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HealthGoalWidget extends StatelessWidget {
  const HealthGoalWidget({super.key});

  static const _goals = [
    _GoalOption(value: 'Weight Loss', label: 'Giảm cân', icon: Icons.trending_down_rounded),
    _GoalOption(value: 'Maintenance', label: 'Duy trì cân nặng', icon: Icons.sync_rounded),
    _GoalOption(value: 'Muscle Gain', label: 'Tăng cân', icon: Icons.trending_up_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Mục tiêu của bạn\\nlà gì?',
        style: AppTypography.headlineLarge.copyWith(color: scheme.onSurface)),
      SizedBox(height: 10.h),
      Text('Chúng tôi sẽ điều chỉnh lượng calo hằng ngày phù hợp với mục tiêu của bạn.',
        style: AppTypography.bodyMedium.copyWith(color: scheme.onSurfaceVariant, fontSize: 16.sp)),
      Expanded(child: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (context, state) => Center(child: Column(mainAxisSize: MainAxisSize.min,
          children: _goals.map((goal) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _GoalCard(goal: goal, selected: state.userGoal == goal.value,
              onTap: () => context.read<OnboardingCubit>().updateGoal(goal.value)),
          )).toList(),
        )),
      )),
    ]);
  }
}

class _GoalOption {
  final String value, label;
  final IconData icon;
  const _GoalOption({required this.value, required this.label, required this.icon});
}

class _GoalCard extends StatelessWidget {
  final _GoalOption goal;
  final bool selected;
  final VoidCallback onTap;
  const _GoalCard({required this.goal, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 19.h),
        borderRadius: 20.r,
        blur: 22,
        child: Row(children: [
          Icon(goal.icon, size: 26.sp, color: selected ? scheme.primary : scheme.onSurfaceVariant),
          SizedBox(width: 14.w),
          Expanded(child: Text(goal.label, style: AppTypography.titleLarge.copyWith(
            color: scheme.onSurface, fontSize: 18.sp, fontWeight: selected ? FontWeight.w700 : FontWeight.w500))),
          if (selected) Container(
            width: 28.w, height: 28.w,
            decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
            child: Icon(Icons.check, size: 18.sp, color: scheme.onPrimary),
          ),
        ]),
      ),
    );
  }
}
