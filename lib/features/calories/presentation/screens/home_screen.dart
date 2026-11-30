import 'dart:io';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_cubit.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_state.dart';
import 'package:cal_scanner/features/calories/presentation/screens/scan_result_screen.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/weekly_date_picker.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:cal_scanner/theme/theme_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/daily_tracker.dart';
import '../widgets/meal_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  Future<void> _captureFood() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 92);
    if (picked == null || !mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => BlocProvider.value(
      value: context.read<FoodLogCubit>(), child: ScanResultScreen(imageFile: File(picked.path)))));
  }

  void _showAppearanceMenu() {
    showModalBottomSheet<void>(context: context, backgroundColor: Colors.transparent, builder: (sheetContext) => SafeArea(
      child: Padding(padding: const EdgeInsets.all(16), child: GlassSurface(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Giao diện', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          _AppearanceOption(icon: Icons.brightness_auto_rounded, label: 'Theo hệ thống', selected: ThemeController.mode.value == ThemeMode.system, onTap: () => _setAppearance(sheetContext, ThemeMode.system)),
          _AppearanceOption(icon: Icons.light_mode_rounded, label: 'Sáng', selected: ThemeController.mode.value == ThemeMode.light, onTap: () => _setAppearance(sheetContext, ThemeMode.light)),
          _AppearanceOption(icon: Icons.dark_mode_rounded, label: 'Tối', selected: ThemeController.mode.value == ThemeMode.dark, onTap: () => _setAppearance(sheetContext, ThemeMode.dark)),
        ]),
      )),
    ));
  }
  Future<void> _setAppearance(BuildContext ctx, ThemeMode mode) async {
    await ThemeController.setMode(mode);
    if (ctx.mounted) Navigator.pop(ctx);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CAL SCANNER', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 2, color: theme.colorScheme.primary, fontWeight: FontWeight.w800)),
          Text('Hôm nay ăn gì?', style: AppTypography.headlineMedium.copyWith(color: theme.colorScheme.onSurface, fontSize: 20.sp)),
        ]),
        actions: [IconButton(tooltip: 'Đổi giao diện', onPressed: _showAppearanceMenu, icon: Icon(dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded)), const SizedBox(width: 8)],
      ),
      body: GlassBackdrop(child: SafeArea(bottom: false, child: SingleChildScrollView(
        padding: EdgeInsets.only(top: 76.h, bottom: 112.h),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BlocBuilder<FoodLogCubit, FoodLogState>(builder: (context, state) => WeekDatePicker(
            selectedDate: state.selectedDate, onDateSelected: (date) => context.read<FoodLogCubit>().selectDate(date))),
          SizedBox(height: 18.h),
          BlocBuilder<FoodLogCubit, FoodLogState>(builder: (context, state) {
            if (state.isLoading) return const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()));
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              DailyTracker(calories: state.totalCalories, protein: state.totalProtein, carbs: state.totalCarbs, fat: state.totalFat),
              SizedBox(height: 28.h),
              Padding(padding: EdgeInsets.symmetric(horizontal: 20.w), child: Row(children: [
                Expanded(child: Text('Nhật ký bữa ăn', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
                GlassSurface(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), borderRadius: 30, blur: 16,
                  child: Text(state.meals.length.toString() + ' món', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary))),
              ])),
              SizedBox(height: 14.h),
              MealList(meals: state.meals),
            ]);
          }),
        ]),
      ))),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(padding: const EdgeInsets.symmetric(horizontal: 22), child: SizedBox(
        width: double.infinity, height: 60,
        child: GlassTap(onTap: _captureFood, child: FilledButton.icon(onPressed: _captureFood, icon: const Icon(CupertinoIcons.camera_viewfinder, size: 24),
          label: const Text('Quét món ăn', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF315C43).withValues(alpha: .88), foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: Colors.white.withValues(alpha: .32))), elevation: 8))),
      )),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassTap(
        onTap: onTap,
        child: GlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          borderRadius: 18,
          blur: 20,
          child: Row(children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onSurface))),
            if (selected) Icon(Icons.check_circle_rounded, color: scheme.primary),
          ]),
        ),
      ),
    );
  }
}
