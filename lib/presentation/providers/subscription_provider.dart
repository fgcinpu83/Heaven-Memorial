import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/usecases/subscription/check_premium_usecase.dart';
import '../../domain/usecases/subscription/get_offerings_usecase.dart';
import '../../injection/injection_container.dart';

// ── State ────────────────────────────────────────────────────

class SubscriptionState {
  const SubscriptionState({
    this.isPremium = false,
    this.offerings,
    this.isLoading = false,
    this.isPurchasing = false,
    this.error,
  });

  final bool isPremium;
  final Offerings? offerings;
  final bool isLoading;
  final bool isPurchasing;
  final String? error;

  Package? get monthlyPackage => offerings?.current?.availablePackages
      .where((p) => p.storeProduct.identifier == AppConstants.rcMonthlyProductId)
      .firstOrNull;

  Package? get yearlyPackage => offerings?.current?.availablePackages
      .where((p) => p.storeProduct.identifier == AppConstants.rcYearlyProductId)
      .firstOrNull;

  SubscriptionState copyWith({
    bool? isPremium,
    Offerings? offerings,
    bool? isLoading,
    bool? isPurchasing,
    String? error,
  }) {
    return SubscriptionState(
      isPremium: isPremium ?? this.isPremium,
      offerings: offerings ?? this.offerings,
      isLoading: isLoading ?? this.isLoading,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      error: error,
    );
  }
}

// ── Notifier ─────────────────────────────────────────────────

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  SubscriptionNotifier() : super(const SubscriptionState()) {
    _listenToPurchaseUpdates();
  }

  void _listenToPurchaseUpdates() {
    Purchases.addCustomerInfoUpdateListener((info) {
      final isPremium = info.entitlements.active
          .containsKey(AppConstants.rcPremiumEntitlement);
      state = state.copyWith(isPremium: isPremium);
    });
  }

  Future<void> initialize() async {
    state = state.copyWith(isLoading: true);

    final premiumResult = await sl<CheckPremiumUseCase>().call();
    final offeringsResult = await sl<GetOfferingsUseCase>().call();

    final isPremium =
        premiumResult.fold((_) => false, (v) => v);
    final offerings =
        offeringsResult.fold((_) => null, (v) => v);

    state = state.copyWith(
      isPremium: isPremium,
      offerings: offerings,
      isLoading: false,
    );
  }

  Future<bool> purchase(Package package) async {
    state = state.copyWith(isPurchasing: true);
    try {
      final customerInfo = await Purchases.purchasePackage(package);
      final isPremium = customerInfo.entitlements.active
          .containsKey(AppConstants.rcPremiumEntitlement);
      state = state.copyWith(isPremium: isPremium, isPurchasing: false);
      return isPremium;
    } on PurchasesErrorCode catch (e) {
      if (e == PurchasesErrorCode.purchaseCancelledError) {
        state = state.copyWith(isPurchasing: false);
      } else {
        state = state.copyWith(
          isPurchasing: false,
          error: 'Purchase failed. Please try again.',
        );
      }
      return false;
    } catch (e) {
      state = state.copyWith(
        isPurchasing: false,
        error: 'An unexpected error occurred.',
      );
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    state = state.copyWith(isLoading: true);
    try {
      final customerInfo = await Purchases.restorePurchases();
      final isPremium = customerInfo.entitlements.active
          .containsKey(AppConstants.rcPremiumEntitlement);
      state =
          state.copyWith(isPremium: isPremium, isLoading: false);
      return isPremium;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Restore failed: $e',
      );
      return false;
    }
  }

  void clearError() => state = state.copyWith(error: null);
}

final subscriptionNotifierProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>(
        (_) => SubscriptionNotifier());

final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(subscriptionNotifierProvider).isPremium;
});
