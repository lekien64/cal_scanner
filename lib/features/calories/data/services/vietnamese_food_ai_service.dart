import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../domain/entities/food.dart';

/// Runs the Vietnamese food classifier fully on-device.
/// The model classifies food type only; nutrition values below are
/// approximate reference values per 100 g, not image-based portion estimates.
class VietnameseFoodAiService {
  static const int _imageSize = 224;
  static const List<_FoodNutrition> _foods = [
    _FoodNutrition('Bánh cuốn', 150, 5.0, 25.0, 3.0),
    _FoodNutrition('Bánh giò', 220, 7.0, 30.0, 8.0),
    _FoodNutrition('Bánh mì thịt', 250, 10.0, 35.0, 8.0),
    _FoodNutrition('Bún bò Huế', 120, 7.0, 15.0, 4.0),
    _FoodNutrition('Bún chả', 170, 10.0, 18.0, 6.0),
    _FoodNutrition('Bún đậu mắm tôm', 190, 9.0, 22.0, 8.0),
    _FoodNutrition('Bún thịt nướng', 165, 9.0, 20.0, 6.0),
    _FoodNutrition('Cháo lòng', 110, 6.0, 14.0, 3.0),
    _FoodNutrition('Cốm dẹp', 350, 7.0, 75.0, 2.0),
    _FoodNutrition('Cơm tấm', 190, 5.0, 30, 4.0),
    _FoodNutrition('Cơm rang', 210, 5.0, 30, 7.0),
    _FoodNutrition('Phở bò', 110, 7.0, 13.0, 3.0),
    _FoodNutrition('Gỏi cuốn', 95, 5.0, 12.0, 2.0),
    _FoodNutrition('Xôi', 200, 4.0, 40.0, 3.0),
  ];

  static const List<String> _labels = [
    'Steamed Rice Rolls',
    'Vietnamese pyramid rice dumpling',
    'Grilled Pork Banh Mi',
    'Hue-style Spicy Beef Noodle Soup',
    'Grilled Pork with Vermicelli',
    'Vermicelli with Tofu',
    'Grilled Pork Vermicelli',
    'Pork Offal Porridge',
    'Flattened green rice',
    'Broken Rice',
    'Fried Rice',
    'Beef Pho',
    'Spring Rolls',
    'Sticky Rice',
  ];

  static Interpreter? _interpreter;
  static Future<void>? _loading;

  Future<Food> recognize(File imageFile) async {
    if (!await imageFile.exists()) {
      throw const FileSystemException('Không tìm thấy ảnh.');
    }
    await _ensureLoaded();

    final decoded = img.decodeImage(await imageFile.readAsBytes());
    if (decoded == null) {
      throw const FormatException('Không thể đọc ảnh. Vui lòng chụp lại.');
    }

    final resized = img.copyResize(
      decoded,
      width: _imageSize,
      height: _imageSize,
      interpolation: img.Interpolation.linear,
    );

    // MobileNetV3 was exported with include_preprocessing=true.
    // Its input tensor expects RGB pixel values in the 0..255 range.
    final input = [
      List.generate(
        _imageSize,
        (y) => List.generate(
          _imageSize,
          (x) {
            final pixel = resized.getPixel(x, y);
            return <double>[pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()];
          },
        ),
      ),
    ];

    final output = [List<double>.filled(_labels.length, 0)];
    _interpreter!.run(input, output);

    var bestIndex = 0;
    for (var i = 1; i < output[0].length; i++) {
      if (output[0][i] > output[0][bestIndex]) bestIndex = i;
    }

    final confidence = output[0][bestIndex];
    if (confidence < 0.35) {
      throw const FormatException(
        'AI chưa nhận diện rõ món ăn. Vui lòng chụp ảnh rõ hơn hoặc nhập món ăn thủ công.',
      );
    }

    final nutrition = _foods[bestIndex];
    return Food(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: nutrition.name,
      calories: nutrition.calories,
      protein: nutrition.protein,
      carbs: nutrition.carbs,
      fat: nutrition.fat,
      quantity: 100,
      timestamp: DateTime.now(),
    );
  }

  Future<void> _ensureLoaded() {
    if (_interpreter != null) return Future.value();
    return _loading ??= _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/model.tflite');
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _loading = null;
  }
}

class _FoodNutrition {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const _FoodNutrition(
    this.name,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
  );
}
