import 'package:cal_scanner/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HeightWeightWidget extends StatefulWidget {
  const HeightWeightWidget({super.key});
  @override
  State<HeightWeightWidget> createState() => _HeightWeightWidgetState();
}

class _HeightWeightWidgetState extends State<HeightWeightWidget> {
  static const int _minHeight = 100, _maxHeight = 220;
  static const int _minWeight = 30, _maxWeight = 250;
  int _heightCm = 170, _weightKg = 70;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<OnboardingCubit>();
      cubit.updateHeight(_heightCm.toDouble());
      cubit.updateWeight(_weightKg.toDouble());
    });
  }

  void _updateHeight(int value) {
    setState(() => _heightCm = value);
    context.read<OnboardingCubit>().updateHeight(value.toDouble());
  }

  void _updateWeight(int value) {
    setState(() => _weightKg = value);
    context.read<OnboardingCubit>().updateWeight(value.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Chiều cao và cân nặng',
          style: AppTypography.headlineLarge.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700)),
        SizedBox(height: 10.h),
        Text('Nhập thông tin cơ thể để tính nhu cầu năng lượng hằng ngày.',
          style: AppTypography.bodyMedium.copyWith(color: scheme.onSurfaceVariant, fontSize: 16.sp, height: 1.5)),
        SizedBox(height: 38.h),
        Row(children: const [
          Expanded(child: _PickerLabel('CHIỀU CAO', 'cm')),
          Expanded(child: _PickerLabel('CÂN NẶNG', 'kg')),
        ]),
        SizedBox(height: 12.h),
        SizedBox(
          height: 250.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(left: 4, right: 4,
                child: Container(height: 58.h, decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: scheme.outlineVariant.withValues(alpha: .65)),
                ))),
              Row(children: [
                Expanded(child: _NumberWheel(min: _minHeight, max: _maxHeight, selected: _heightCm, unit: 'cm', onChanged: _updateHeight)),
                Expanded(child: _NumberWheel(min: _minWeight, max: _maxWeight, selected: _weightKg, unit: 'kg', onChanged: _updateWeight)),
              ]),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        Center(child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(30.r)),
          child: Text('$_heightCm cm  ·  $_weightKg kg',
            style: AppTypography.titleLarge.copyWith(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: 18.sp)),
        )),
      ],
    );
  }
}

class _PickerLabel extends StatelessWidget {
  final String title, unit;
  const _PickerLabel(this.title, this.unit);
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(children: [
      Text(title, style: AppTypography.labelLarge.copyWith(color: scheme.onSurface, fontSize: 14.sp, letterSpacing: .5)),
      SizedBox(height: 4.h),
      Text('Đơn vị: $unit', style: AppTypography.bodySmall.copyWith(color: scheme.onSurfaceVariant, fontSize: 12.sp)),
    ]);
  }
}

class _NumberWheel extends StatefulWidget {
  final int min, max, selected;
  final String unit;
  final ValueChanged<int> onChanged;
  const _NumberWheel({required this.min, required this.max, required this.selected, required this.unit, required this.onChanged});
  @override
  State<_NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<_NumberWheel> {
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.selected - widget.min);
  late int _selected = widget.selected;

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListWheelScrollView.useDelegate(
      controller: _controller, itemExtent: 54.h, diameterRatio: 3.0, perspective: 0.001,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (index) {
        final value = widget.min + index;
        setState(() => _selected = value);
        widget.onChanged(value);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: widget.max - widget.min + 1,
        builder: (context, index) {
          final value = widget.min + index;
          final selected = value == _selected;
          return Center(child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 130),
            style: TextStyle(fontSize: selected ? 25.sp : 19.sp,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant.withValues(alpha: .78), height: 1.1),
            child: Text('$value ${widget.unit}'),
          ));
        },
      ),
    );
  }
}
