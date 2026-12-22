/*
 * settings_screen.dart - notification switches, language, legal,
 * about, and delete account.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_info.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';
import 'package:food_delivery_app/features/profile/presentation/widgets/menu_group.dart';
import 'package:food_delivery_app/features/settings/domain/app_settings.dart';
import 'package:food_delivery_app/features/settings/domain/legal_document.dart';
import 'package:food_delivery_app/features/settings/presentation/providers/settings_controller.dart';

/*
 * SettingsScreen - every change saves immediately (no Save button).
 **/
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /*
   * _pickLanguage - radio list in a bottom sheet.
   **/
  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final picked = await showModalBottomSheet<AppLanguage>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (sheetContext) => SafeArea(
        child: RadioGroup<AppLanguage>(
          groupValue: settings.language,
          onChanged: (l) => Navigator.of(sheetContext).pop(l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final l in AppLanguage.values)
                RadioListTile<AppLanguage>(
                  value: l,
                  title: Text(l.label),
                  activeColor: AppColors.primary,
                ),
              const SizedBox(height: AppSizes.md),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      ref.read(settingsProvider.notifier).save(
        settings.copyWith(language: picked),
      );
    }
  }

  /*
   * _deleteAccount - destructive, so the user must confirm. The
   * server deletes the auth user; every table cascades from it.
   **/
  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'Your profile, addresses, saved cards and order history will be '
          'permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final done = await ref
        .read(deleteAccountProvider.notifier)
        .deleteAccount();
    if (done && context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(deleteAccountProvider, context);
    final s = ref.watch(settingsProvider);
    final save = ref.read(settingsProvider.notifier).save;
    final navigator = Navigator.of(context);

    Widget toggle(bool value, ValueChanged<bool>? onChanged) => Switch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.primary,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'Settings'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: [
                  const _GroupLabel('NOTIFICATIONS'),
                  MenuGroup(
                    children: [
                      MenuTile(
                        icon: Icons.notifications_active_outlined,
                        iconColor: AppColors.accentGold,
                        label: 'Push notifications',
                        trailing: toggle(
                          s.pushNotifications,
                          (v) => save(s.copyWith(pushNotifications: v)),
                        ),
                      ),
                      // Order updates depend on push being on.
                      MenuTile(
                        icon: Icons.delivery_dining_outlined,
                        iconColor: AppColors.success,
                        label: 'Order updates',
                        trailing: toggle(
                          s.pushNotifications && s.orderUpdates,
                          s.pushNotifications
                              ? (v) => save(s.copyWith(orderUpdates: v))
                              : null,
                        ),
                      ),
                      MenuTile(
                        icon: Icons.mail_outline,
                        iconColor: AppColors.accentBlue,
                        label: 'Promotional emails',
                        trailing: toggle(
                          s.promoEmails,
                          (v) => save(s.copyWith(promoEmails: v)),
                        ),
                      ),
                    ],
                  ),
                  const _GroupLabel('PREFERENCES'),
                  MenuGroup(
                    children: [
                      MenuTile(
                        icon: Icons.language,
                        iconColor: AppColors.accentIndigo,
                        label: 'Language',
                        trailing: Text(
                          s.language.label,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        onTap: () => _pickLanguage(context, ref, s),
                      ),
                    ],
                  ),
                  const _GroupLabel('ABOUT'),
                  MenuGroup(
                    children: [
                      for (final doc in LegalDocument.values)
                        MenuTile(
                          icon: doc == LegalDocument.privacy
                              ? Icons.privacy_tip_outlined
                              : Icons.description_outlined,
                          iconColor: AppColors.accentTeal,
                          label: doc.title,
                          onTap: () => navigator.pushNamed(
                            AppRoutes.legal,
                            arguments: doc,
                          ),
                        ),
                      // Flutter's built-in licence page (required for
                      // open-source packages we ship).
                      MenuTile(
                        icon: Icons.info_outline,
                        iconColor: AppColors.accentOrange,
                        label: 'Open-source licences',
                        onTap: () => showLicensePage(
                          context: context,
                          applicationName: AppInfo.name,
                          applicationVersion: AppInfo.version,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),
                  MenuGroup(
                    children: [
                      MenuTile(
                        icon: Icons.delete_forever_outlined,
                        iconColor: AppColors.accentRed,
                        label: 'Delete account',
                        onTap: () => _deleteAccount(context, ref),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Center(
                    child: Text(
                      '${AppInfo.name} · v${AppInfo.version}',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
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

/*
 * _GroupLabel - caption above each group.
 **/
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.xs,
        AppSizes.lg,
        AppSizes.xs,
        AppSizes.sm,
      ),
      child: Text(text, style: AppTextStyles.label),
    );
  }
}
