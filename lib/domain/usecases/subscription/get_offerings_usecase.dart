import 'package:dartz/dartz.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/errors/failures.dart';
import 'check_premium_usecase.dart';

class GetOfferingsUseCase {
  const GetOfferingsUseCase(this._repository);
  final SubscriptionRepository _repository;

  Future<Either<Failure, Offerings>> call() => _repository.getOfferings();
}
