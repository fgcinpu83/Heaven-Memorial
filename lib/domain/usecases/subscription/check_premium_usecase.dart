import 'package:dartz/dartz.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/errors/failures.dart';

abstract class SubscriptionRepository {
  Future<Either<Failure, bool>> isPremium();
  Future<Either<Failure, CustomerInfo>> getCustomerInfo();
  Future<Either<Failure, Offerings>> getOfferings();
  Future<Either<Failure, CustomerInfo>> purchasePackage(Package package);
  Future<Either<Failure, CustomerInfo>> restorePurchases();
  Future<Either<Failure, void>> syncPremiumStatus(String userId, bool isPremium);
}

class CheckPremiumUseCase {
  const CheckPremiumUseCase(this._repository);
  final SubscriptionRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.isPremium();
}
