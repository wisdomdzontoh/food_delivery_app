/*
 * profile_header.dart - big avatar with name and bio.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';

/*
 * ProfileHeader - used by Menu and Personal Info.
 **/
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppNetworkImage(
          url: profile.avatarUrl,
          fallbackIcon: Icons.person,
          width: AppSizes.avatarLg,
          height: AppSizes.avatarLg,
          borderRadius: BorderRadius.circular(AppSizes.avatarLg),
          semanticLabel: 'Profile photo',
        ),
        const SizedBox(width: AppSizes.xl),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.fullName,
                style: AppTextStyles.sectionTitle.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                profile.bio,
                style: AppTextStyles.body.copyWith(color: AppColors.textHint),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
