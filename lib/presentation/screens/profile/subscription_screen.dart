import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/extensions/context_extension.dart';
import '../../providers/subscription_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/loading_overlay.dart';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() =>
      _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  bool _yearlySelected = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(subscriptionNotifierProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(subscriptionNotifierProvider);
    final notifier = ref.read(subscriptionNotifierProvider.notifier);

    ref.listen(subscriptionNotifierProvider, (_, next) {
      if (next.error != null) {
        context.showErrorSnackBar(next.error!);
        notifier.clearError();
      }
      if (next.isPremium) {
        context.showSuccessSnackBar('Welcome to Premium! 🎉');
      }
    });

    return LoadingOverlay(
      isLoading: state.isPurchasing,
      label: 'Processing…',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Premium'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Hero
              const Icon(Icons.star_rounded,
                  size: 64, color: AppColors.primary),
              const SizedBox(height: 16),
              Text('Heaven Memorial Premium',
                  style: AppTextStyles.headlineMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'Unlock all healing tools to support your grief journey.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Feature list
              ..._features.map((f) => _FeatureRow(
                  icon: f.$1, label: f.$2, isPremium: f.$3)),
              const SizedBox(height: 32),

              // Plan toggle
              if (state.offerings != null) ...[
                Row(
                  children: [
                    _PlanChip(
                      label: 'Monthly',
                      price: state.monthlyPackage?.storeProduct
                              .priceString ??
                          '–',
                      isSelected: !_yearlySelected,
                      onTap: () =>
                          setState(() => _yearlySelected = false),
                    ),
                    const SizedBox(width: 12),
                    _PlanChip(
                      label: 'Yearly',
                      badge: 'SAVE 40%',
                      price: state.yearlyPackage?.storeProduct
                              .priceString ??
                          '–',
                      isSelected: _yearlySelected,
                      onTap: () =>
                          setState(() => _yearlySelected = true),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                AppButton(
                  label: state.isPremium
                      ? 'Already Premium ✓'
                      : 'Subscribe Now',
                  onPressed: state.isPremium
                      ? null
                      : () async {
                          final pkg = _yearlySelected
                              ? state.yearlyPackage
                              : state.monthlyPackage;
                          if (pkg == null) return;
                          await notifier.purchase(pkg);
                        },
                  isLoading: state.isPurchasing,
                ),
                const SizedBox(height: 12),

                AppButton(
                  label: 'Restore Purchases',
                  variant: AppButtonVariant.text,
                  onPressed: () => notifier.restorePurchases(),
                  isLoading: state.isLoading,
                ),
              ] else if (state.isLoading) ...[
                const CircularProgressIndicator(),
              ] else ...[
                AppButton(
                  label: 'Load Offerings',
                  onPressed: () => notifier.initialize(),
                  variant: AppButtonVariant.outlined,
                ),
              ],

              const SizedBox(height: 16),
              Text(
                'Subscription auto-renews unless cancelled 24 hours before renewal.',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textHint),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _features = [
    (Icons.headphones_rounded, 'Unlimited guided meditations', true),
    (Icons.book_rounded, 'Unlimited journal entries', false),
    (Icons.folder_special_rounded, 'Encrypted document vault', false),
    (Icons.insights_rounded, 'Advanced mood insights', true),
    (Icons.support_agent_rounded, 'Priority support', true),
  ];
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow(
      {required this.icon,
      required this.label,
      required this.isPremium});
  final IconData icon;
  final String label;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
          if (isPremium)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('PRO',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  )),
            ),
        ],
      ),
    );
  }
}

class _PlanChip extends StatelessWidget {
  const _PlanChip({
    required this.label,
    required this.price,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });
  final String label;
  final String price;
  final bool isSelected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  isSelected ? AppColors.primary : AppColors.divider,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              Text(label, style: AppTextStyles.labelLarge),
              Text(price,
                  style: AppTextStyles.headlineSmall
                      .copyWith(color: AppColors.primary)),
            ],
          ),
        ),
      ),
    );
  }
}
