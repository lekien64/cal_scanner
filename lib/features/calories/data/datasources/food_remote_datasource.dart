import 'dart:io';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/food.dart';

/// Temporary offline-first adapter.
/// The inference engine is enabled only after the Vietnamese TFLite model
/// has been trained, evaluated and published to the Cloudflare model bucket.
class FoodRemoteDataSource {
  Future<Either<Failure, Food>> detectFoodAndCalories(File imageFile) async {
    if (!await imageFile.exists()) {
      return left(CacheFailure('File not found', cause: imageFile.path));
    }
    return left(
      const NetworkFailure(
        'Mô hình AI món Việt chưa được phát hành. Vui lòng chờ bản cập nhật mô hình.',
      ),
    );
  }
}
