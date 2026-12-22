/*
 * personal_info_screen.dart - read-only view of the profile with an
 * EDIT link.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';
import 'package:food_delivery_app/features/profile/presentation/widgets/menu_group.dart';
import 'package:food_delivery_app/features/profile/presentation/widgets/profile_header.dart';

/*
 * PersonalInfoScreen - rebuilds automatically after Edit Profile
 * saves, because both read profileProvider.
 **/
class PersonalInfoScreen extends ConsumerWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: 'Personal Info',
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.editProfile),
                  child: Text(
                    'EDIT',
                    style: AppTextStyles.link.copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: AsyncValueView<UserProfile>(
                value: ref.watch(profileProvider),
                onRetry: () => ref.invalidate(profileProvider),
                data: (p) => ListView(
                  padding: const EdgeInsets.all(AppSizes.screenPadding),
                  children: [
                    ProfileHeader(profile: p),
                    const SizedBox(height: AppSizes.xl),
                    MenuGroup(
                      children: [
                        MenuTile(
                          icon: Icons.person_outline,
                          iconColor: AppColors.accentOrange,
                          label: 'FULL NAME',
                          value: p.fullName,
                        ),
                        MenuTile(
                          icon: Icons.email_outlined,
                          iconColor: AppColors.accentIndigo,
                          label: 'EMAIL',
                          value: p.email,
                        ),
                        MenuTile(
                          icon: Icons.phone_outlined,
                          iconColor: AppColors.accentBlue,
                          label: 'PHONE NUMBER',
                          value: p.phone,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
