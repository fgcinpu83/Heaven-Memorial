import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extension.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: userAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (user) => ListView(
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.primary.withOpacity(0.15),
                    backgroundImage: user?.avatarUrl != null
                        ? NetworkImage(user!.avatarUrl!)
                        : null,
                    child: user?.avatarUrl == null
                        ? Text(
                            user?.fullName
                                    ?.split(' ')
                                    .map((p) => p.isEmpty ? '' : p[0])
                                    .take(2)
                                    .join() ??
                                '?',
                            style: AppTextStyles.headlineLarge
                                .copyWith(color: AppColors.primary),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Center(
              child: Text(
                user?.fullName ?? 'Anonymous',
                style: AppTextStyles.headlineMedium,
              ),
            ),
            Center(
              child: Text(
                user?.email ?? '',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 8),

            // Premium badge
            if (user?.isPremium == true)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'PREMIUM',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 32),

            // Grief info
            _SectionTitle('Grief Journey'),
            _InfoRow(
              icon: Icons.favorite_outline_rounded,
              label: 'Loss Type',
              value: user?.lossType ?? 'Not set',
            ),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Days Since Loss',
              value: user?.daysSinceLoss != null
                  ? '${user!.daysSinceLoss} days'
                  : 'Not set',
            ),
            const SizedBox(height: 24),

            // Subscription
            _SectionTitle('Subscription'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.star_outline_rounded,
                  color: AppColors.primary),
              title: const Text('Upgrade to Premium'),
              subtitle: const Text('Unlock all audio & features'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/subscription'),
            ),
            const Divider(),
            const SizedBox(height: 16),

            // Sign out
            AppButton(
              label: 'Sign Out',
              variant: AppButtonVariant.outlined,
              onPressed: () async {
                await ref
                    .read(authNotifierProvider.notifier)
                    .signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title, style: AppTextStyles.labelLarge),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 20, color: AppColors.textSecondary),
      title: Text(label,
          style:
              AppTextStyles.bodySmall.copyWith(color: AppColors.textHint)),
      subtitle: Text(value, style: AppTextStyles.bodyMedium),
    );
  }
}
