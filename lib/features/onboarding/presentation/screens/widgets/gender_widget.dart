import 'package:cal_scanner/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:cal_scanner/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GenderWidget extends StatelessWidget {
  const GenderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Giới tính sinh học\\ncủa bạn là gì?',
        style: AppTypography.headlineLarge.copyWith(color: scheme.onSurface)),
      SizedBox(height: 10.h),
      Text('Thông tin này giúp tính toán mức trao đổi chất của bạn.',
        style: AppTypography.bodyMedium.copyWith(color: scheme.onSurfaceVariant, fontSize: 16.sp)),
      Expanded(child: Center(
        child: BlocBuilder<OnboardingCubit, OnboardingState>(
          builder: (context, state) => Column(mainAxisSize: MainAxisSize.min, children: [
            _GenderOption(label: 'Nam', icon: Icons.male, selected: state.gender == 'Male',
              onTap: () => context.read<OnboardingCubit>().updateGender('Male')),
            SizedBox(height: 12.h),
            _GenderOption(label: 'Nữ', icon: Icons.female, selected: state.gender == 'Female',
              onTap: () => context.read<OnboardingCubit>().updateGender('Female')),
          ]),
        ),
      )),
    ]);
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _GenderOption({required this.label, required this.icon, required this.selected, required this.onTap});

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
          Icon(icon, size: 26.sp, color: selected ? scheme.primary : scheme.onSurfaceVariant),
          SizedBox(width: 14.w),
          Expanded(child: Text(label, style: AppTypography.titleLarge.copyWith(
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
