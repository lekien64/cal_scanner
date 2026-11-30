import 'dart:io';
import 'package:cal_scanner/app_widgets/buttons/back_button.dart';
import 'package:cal_scanner/core/extensions/capital_first_extension.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/macros_card.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cal_scanner/theme/glass_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide VerticalDivider;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../domain/entities/food.dart';
import '../cubit/food_log_cubit.dart';
import '../cubit/food_log_state.dart';

class ScanResultScreen extends StatefulWidget {
  final File imageFile;
  const ScanResultScreen({super.key, required this.imageFile});
  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  bool _dialogShown = false;
  Food? _meal;
  String? _error;
  bool _scanStarted = false;

  void _showDialog(BuildContext context) {
    _dialogShown = true;
    showCupertinoDialog(context: context, barrierDismissible: false, builder: (_) => const CupertinoAlertDialog(
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(height: 8), CupertinoActivityIndicator(radius: 14), SizedBox(height: 16),
        Text('Đang phân tích món ăn...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        SizedBox(height: 6), Text('Nhận diện món ăn và ước tính dinh dưỡng', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: CupertinoColors.secondaryLabel)), SizedBox(height: 8),
      ]),
    ));
  }
  void _dismissDialog(BuildContext context) {
    if (!_dialogShown) return;
    _dialogShown = false;
    Navigator.of(context, rootNavigator: true).pop();
  }
  String _localizedError(String message) {
    if (message.contains('Mô hình AI món Việt')) return message;
    if (message.contains('Missing GROK_API_KEY')) return 'Thiếu khóa API. Vui lòng kiểm tra cấu hình ứng dụng.';
    if (message.contains('File not found')) return 'Không tìm thấy ảnh. Vui lòng chụp lại.';
    if (message.contains('API error') || message.contains('Invalid API response')) return 'Dịch vụ phân tích đang gặp sự cố. Vui lòng thử lại sau.';
    if (message.contains('No JSON') || message.contains('Invalid JSON')) return 'Không đọc được kết quả phân tích. Vui lòng chụp ảnh rõ hơn.';
    return 'Không thể phân tích món ăn. Vui lòng thử lại.';
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scanStarted) return;
      _scanStarted = true;
      context.read<FoodLogCubit>().addMealFromImage(widget.imageFile);
    });
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.read<FoodLogCubit>().state.isScanning && !_dialogShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_dialogShown) _showDialog(context);
      });
    }
  }
  @override
  void dispose() {
    if (_dialogShown) {
      try { Navigator.of(context, rootNavigator: true).pop(); } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<FoodLogCubit, FoodLogState>(
      listener: (context, state) {
        if (state.isScanning && !_dialogShown) {
          _showDialog(context);
        } else if (!state.isScanning && _dialogShown) {
          _dismissDialog(context);
          if (state.scannedMeal != null || state.error != null) {
            setState(() { _meal = state.scannedMeal; _error = state.error; });
          }
        } else if (!state.isScanning && (state.scannedMeal != null || state.error != null) && _meal == null && _error == null) {
          setState(() { _meal = state.scannedMeal; _error = state.error; });
        }
      },
      builder: (context, state) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: AppBackButton(),
          title: Text('Kết quả nhận diện', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.transparent,
        ),
        body: GlassBackdrop(child: SafeArea(child:
          _error != null
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: GlassSurface(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48), const SizedBox(height: 12),
                Text(_localizedError(_error!), textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 18),
                FilledButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.camera_alt_outlined), label: const Text('Chụp lại')),
              ]))))
            : _meal == null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: GlassSurface(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CircularProgressIndicator(), const SizedBox(height: 14),
                  Text('Đang phân tích món ăn...', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 5), Text('Đang nhận diện hình ảnh và ước tính dinh dưỡng', style: theme.textTheme.bodySmall),
                ]))))
              : SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 32), child: Column(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(26), child: Image.file(widget.imageFile, height: 220, width: double.infinity, fit: BoxFit.cover)),
                  const SizedBox(height: 18),
                  Text(_meal!.name.capitalizeFirst(), textAlign: TextAlign.center, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 18),
                  GlassSurface(padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18), child: Column(children: [
                    Text(_meal!.calories.toStringAsFixed(0), style: AppTypography.displayLarge.copyWith(color: const Color(0xFFE98A38), fontSize: 54)),
                    Text('kcal ước tính', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 18),
                    _FoodMacros(meal: _meal!),
                  ])),
                  const SizedBox(height: 18),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.auto_awesome_rounded, size: 16, color: theme.colorScheme.primary), const SizedBox(width: 7),
                    Flexible(child: Text('Các chỉ số là ước tính từ phân tích AI', textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
                  ]),
                ])),
        )),
      ),
    );
  }
}

class _FoodMacros extends StatelessWidget {
  final Food meal;
  const _FoodMacros({required this.meal});
  @override
  Widget build(BuildContext context) => Row(children: [
    MacroItem(value: meal.protein.toInt().toString() + 'g', label: 'Chất đạm', color: const Color(0xFF4A90D9)),
    const VerticalDivider(),
    MacroItem(value: meal.carbs.toInt().toString() + 'g', label: 'Tinh bột', color: const Color(0xFFE98A38)),
    const VerticalDivider(),
    MacroItem(value: meal.fat.toInt().toString() + 'g', label: 'Chất béo', color: const Color(0xFF6D9B72)),
  ]);
}
