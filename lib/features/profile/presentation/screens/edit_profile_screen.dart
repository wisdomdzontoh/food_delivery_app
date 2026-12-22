/*
 * edit_profile_screen.dart - edit name, email, phone and bio.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/app_text_field.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';

/*
 * EditProfileScreen - waits for the profile, then shows the form
 * pre-filled with it.
 **/
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'Edit Profile'),
            Expanded(
              child: AsyncValueView<UserProfile>(
                value: ref.watch(profileProvider),
                onRetry: () => ref.invalidate(profileProvider),
                data: (p) => _EditProfileForm(initial: p),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _EditProfileForm - controllers are created once from [initial].
 **/
class _EditProfileForm extends ConsumerStatefulWidget {
  const _EditProfileForm({required this.initial});

  final UserProfile initial;

  @override
  ConsumerState<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<_EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.fullName);
  late final _email = TextEditingController(text: widget.initial.email);
  late final _phone = TextEditingController(text: widget.initial.phone);
  late final _bio = TextEditingController(text: widget.initial.bio);

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  /*
   * _save - validate, save, confirm, go back.
   **/
  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(saveProfileProvider.notifier).save(
      widget.initial.copyWith(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        bio: _bio.text.trim(),
      ),
    );
    if (!ok || !mounted) return;
    AppSnackBar.show(context, 'Profile updated');
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(saveProfileProvider, context);
    final saving = ref.watch(saveProfileProvider).isLoading;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          Center(child: _Avatar(url: widget.initial.avatarUrl)),
          const SizedBox(height: AppSizes.xl),
          AppTextField(
            label: 'Full name',
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            validator: Validators.name,
          ),
          const SizedBox(height: AppSizes.lg),
          AppTextField(
            label: 'Email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: Validators.email,
          ),
          const SizedBox(height: AppSizes.lg),
          AppTextField(
            label: 'Phone number',
            controller: _phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
            validator: Validators.phone,
          ),
          const SizedBox(height: AppSizes.lg),
          AppTextField(
            label: 'Bio',
            controller: _bio,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSizes.xl),
          PrimaryButton(label: 'Save', isLoading: saving, onPressed: _save),
        ],
      ),
    );
  }
}

/*
 * _Avatar - photo with an edit badge (photo upload comes with the
 * backend: it needs image_picker and storage).
 **/
class _Avatar extends StatelessWidget {
  const _Avatar({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AppNetworkImage(
          url: url,
          fallbackIcon: Icons.person,
          width: AppSizes.avatarXl,
          height: AppSizes.avatarXl,
          borderRadius: BorderRadius.circular(AppSizes.avatarXl),
          semanticLabel: 'Profile photo',
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: IconButton(
            tooltip: 'Change photo',
            onPressed: () =>
                AppSnackBar.show(context, 'Photo upload is coming soon'),
            icon: const Icon(Icons.edit_outlined, size: AppSizes.md + 2),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              side: const BorderSide(color: AppColors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
