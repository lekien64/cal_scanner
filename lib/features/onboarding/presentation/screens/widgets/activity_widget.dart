import 'package:cal_scanner/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:cal_scanner/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ActivityWidget extends StatelessWidget {
  const ActivityWidget({super.key});

  static const List<Map<String, String>> _levels = [
    {'value': 'Sedentary', 'label': 'Ít vận động', 'description': 'Ít hoặc không tập thể dục'},
    {'value': 'Light', 'label': 'Vận động nhẹ', 'description': 'Tập thể dục 1–3 ngày/tuần'},
    {'value': 'Moderate', 'label': 'Vận động vừa phải', 'description': 'Tập thể dục 3–5 ngày/tuần'},
    {'value': 'Active', 'label': 'Năng động', 'description': 'Tập thể dục 6–7 ngày/tuần'},
    {'value': 'Very Active', 'label': 'Rất năng động', 'description': 'Vận động cường độ cao mỗi ngày'},
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Mức độ vận động của bạn?',
          style: AppTypography.headlineLarge.copyWith(color: scheme.onSurface)),
        SizedBox(height: 10.h),
        Text('Mức độ hoạt động hằng ngày ảnh hưởng đến nhu cầu calo.',
          style: AppTypography.bodyMedium.copyWith(color: scheme.onSurfaceVariant, fontSize: 16.sp)),
        SizedBox(height: 24.h),
        BlocBuilder<OnboardingCubit, OnboardingState>(
          builder: (context, state) => Column(children: _levels.map((item) {
            final selected = state.activityLevel == item['value'];
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: _ActivityCard(
                label: item['label']!, description: item['description']!,
                selected: selected,
                onTap: () => context.read<OnboardingCubit>().updateActivityLevel(item['value']!),
              ),
            );
          }).toList()),
        ),
      ]),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final String label, description;
  final bool selected;
  final VoidCallback onTap;
  const _ActivityCard({required this.label, required this.description, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        child: GlassSurface(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
          borderRadius: 20.r,
          blur: 22,
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: AppTypography.titleLarge.copyWith(
                color: scheme.onSurface, fontSize: 17.sp,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600)),
              SizedBox(height: 5.h),
              Text(description, style: AppTypography.bodyMedium.copyWith(
                color: scheme.onSurfaceVariant, fontSize: 14.sp)),
            ])),
            if (selected) Container(
              width: 28.w, height: 28.w,
              decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
              child: Icon(Icons.check, color: scheme.onPrimary, size: 18.sp),
            ),
          ]),
        ),
      ),
    );
  }
}
