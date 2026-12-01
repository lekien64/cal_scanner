import 'dart:io';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/food.dart';
import '../services/vietnamese_food_ai_service.dart';

/// Offline on-device Vietnamese food recognition adapter.
class FoodRemoteDataSource {
  final VietnameseFoodAiService _ai;

  FoodRemoteDataSource({VietnameseFoodAiService? ai})
      : _ai = ai ?? VietnameseFoodAiService();

  Future<Either<Failure, Food>> detectFoodAndCalories(File imageFile) async {
    if (!await imageFile.exists()) {
      return left(CacheFailure('Không tìm thấy ảnh', cause: imageFile.path));
    }

    try {
      final food = await _ai.recognize(imageFile);
      return right(food);
    } on FormatException catch (error) {
      return left(const NetworkFailure('AI chưa nhận diện được món ăn rõ ràng. Vui lòng thử ảnh khác.'));
    } catch (error) {
      return left(NetworkFailure('Không thể khởi tạo mô hình AI ngoại tuyến: $error'));
    }
  }
}
