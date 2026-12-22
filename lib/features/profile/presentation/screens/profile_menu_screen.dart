/*
 * profile_menu_screen.dart - "Profile" menu: account, shopping,
 * help and log out.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';
import 'package:food_delivery_app/features/profile/presentation/widgets/menu_group.dart';
import 'package:food_delivery_app/features/profile/presentation/widgets/profile_header.dart';

/*
 * ProfileMenuScreen - each row has its own accent colour (Figma).
 **/
class ProfileMenuScreen extends ConsumerWidget {
  const ProfileMenuScreen({super.key});

  /*
   * _logOut - confirm, sign out, then reset the stack to Login.
   **/
  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to order.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Log out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await ref.read(signOutProvider.notifier).signOut();
    if (ok && context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(signOutProvider, context);
    final navigator = Navigator.of(context);
    void soon(String what) => AppSnackBar.show(context, '$what is coming soon');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'Profile'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: [
                  AsyncValueView<UserProfile>(
                    value: ref.watch(profileProvider),
                    onRetry: () => ref.invalidate(profileProvider),
                    data: (p) => ProfileHeader(profile: p),
                  ),
                  const SizedBox(height: AppSizes.xl),
                  MenuGroup(
                    children: [
                      MenuTile(
                        icon: Icons.person_outline,
                        iconColor: AppColors.accentOrange,
                        label: 'Personal Info',
                        onTap: () => navigator.pushNamed(AppRoutes.personalInfo),
                      ),
                      MenuTile(
                        icon: Icons.map_outlined,
                        iconColor: AppColors.accentIndigo,
                        label: 'Addresses',
                        onTap: () => navigator.pushNamed(AppRoutes.addresses),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg - 4),
                  MenuGroup(
                    children: [
                      MenuTile(
                        icon: Icons.shopping_bag_outlined,
                        iconColor: AppColors.accentBlue,
                        label: 'Cart',
                        onTap: () => navigator.pushNamed(AppRoutes.cart),
                      ),
                      MenuTile(
                        icon: Icons.favorite_border,
                        iconColor: AppColors.accentIndigo,
                        label: 'Favourite',
                        onTap: () => navigator.pushNamed(AppRoutes.favourites),
                      ),
                      MenuTile(
                        icon: Icons.receipt_long_outlined,
                        iconColor: AppColors.accentGold,
                        label: 'My Orders',
                        onTap: () => navigator.pushNamed(AppRoutes.orders),
                      ),
                      MenuTile(
                        icon: Icons.notifications_none,
                        iconColor: AppColors.accentGold,
                        label: 'Notifications',
                        onTap: () => soon('Notifications'),
                      ),
                      MenuTile(
                        icon: Icons.credit_card,
                        iconColor: AppColors.accentBlue,
                        label: 'Payment Method',
                        onTap: () => navigator.pushNamed(AppRoutes.payment),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg - 4),
                  MenuGroup(
                    children: [
                      MenuTile(
                        icon: Icons.help_outline,
                        iconColor: AppColors.accentOrange,
                        label: 'FAQs',
                        onTap: () => soon('FAQs'),
                      ),
                      MenuTile(
                        icon: Icons.rate_review_outlined,
                        iconColor: AppColors.accentTeal,
                        label: 'User Reviews',
                        onTap: () => soon('User reviews'),
                      ),
                      MenuTile(
                        icon: Icons.settings_outlined,
                        iconColor: AppColors.accentIndigo,
                        label: 'Settings',
                        onTap: () => soon('Settings'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg - 4),
                  MenuGroup(
                    children: [
                      MenuTile(
                        icon: Icons.logout,
                        iconColor: AppColors.accentRed,
                        label: 'Log Out',
                        onTap: () => _logOut(context, ref),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
