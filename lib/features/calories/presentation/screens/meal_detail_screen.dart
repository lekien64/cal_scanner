import 'package:cal_scanner/app_widgets/buttons/back_button.dart';
import 'package:cal_scanner/core/extensions/capital_first_extension.dart';
import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/core/extensions/widget_extension.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_cubit.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/macros_card.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide VerticalDivider;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/food.dart';
import 'package:timeago/timeago.dart' as timeago;

class MealDetailScreen extends StatelessWidget {
  final Food meal;
  const MealDetailScreen({super.key, required this.meal});

  void _deleteMeal(BuildContext context) {
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Xóa bữa ăn'),
      content: const Text('Bạn có chắc chắn muốn xóa bữa ăn này không?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Hủy')),
        TextButton(onPressed: () {
          context.read<FoodLogCubit>().deleteMeal(meal);
          Navigator.pop(dialogContext);
          Navigator.pop(context);
        }, child: const Text('Xóa', style: TextStyle(color: Colors.red))),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent, centerTitle: false,
        leading: AppBackButton(),
        actions: [IconButton(icon: const Icon(CupertinoIcons.delete, color: Colors.redAccent), onPressed: () => _deleteMeal(context)).paddingOnly(right: 10)],
      ),
      body: GlassBackdrop(child: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          if (meal.imageUrl != null) ...[
            ClipRRect(borderRadius: BorderRadius.circular(26), child: Image.network(meal.imageUrl!, height: 210, width: double.infinity, fit: BoxFit.cover)),
            const SizedBox(height: 22),
          ],
          Text(meal.name.capitalizeFirst(), textAlign: TextAlign.center, style: AppTypography.headlineMedium.copyWith(color: theme.colorScheme.onSurface)),
          const SizedBox(height: 20),
          GlassSurface(padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16), child: Column(children: [
            Text(meal.calories.toStringAsFixed(0), style: AppTypography.displayLarge.copyWith(fontSize: 58, color: const Color(0xFFE98A38))),
            Text('kcal', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 24),
            Row(children: [
              MacroItem(value: meal.protein.toStringAsFixed(0) + 'g', label: 'Chất đạm', color: const Color(0xFF4A90D9)),
              const VerticalDivider(),
              MacroItem(value: meal.carbs.toStringAsFixed(0) + 'g', label: 'Tinh bột', color: const Color(0xFFE98A38)),
              const VerticalDivider(),
              MacroItem(value: meal.fat.toStringAsFixed(0) + 'g', label: 'Chất béo', color: const Color(0xFF6D9B72)),
            ]),
          ])),
          const SizedBox(height: 22),
          GlassSurface(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15), child: Row(children: [
            Icon(Icons.access_time_rounded, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text('Đã ghi nhận', style: theme.textTheme.bodyMedium)),
            Text(timeago.format(meal.timestamp, locale: 'vi'), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ])),
        ]),
      ))),
    );
  }
}
