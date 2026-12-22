/*
 * addresses_screen.dart - "My Address": pick, edit, delete, add.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';
import 'package:food_delivery_app/features/profile/presentation/widgets/address_tile.dart';

/*
 * AddressesScreen - tapping a tile makes it the delivery address.
 **/
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  /*
   * _delete - confirm, then optimistic delete with error feedback.
   **/
  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Address address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text(address.line),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Delete',
              style: AppTextStyles.link.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(addressesProvider.notifier).delete(address.id);
    } catch (error) {
      if (context.mounted) {
        AppSnackBar.show(context, AppException.messageFor(error));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedAddressProvider);
    final navigator = Navigator.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'My Address'),
            Expanded(
              child: AsyncValueView<List<Address>>(
                value: ref.watch(addressesProvider),
                onRetry: () => ref.invalidate(addressesProvider),
                data: (addresses) => addresses.isEmpty
                    ? const EmptyState(
                        icon: Icons.location_off_outlined,
                        title: 'No saved addresses',
                        message: 'Add an address so we know where to deliver.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSizes.screenPadding),
                        itemCount: addresses.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSizes.md + 4),
                        itemBuilder: (_, i) {
                          final address = addresses[i];
                          return AddressTile(
                            address: address,
                            selected: address.id == selected?.id,
                            onTap: () {
                              ref
                                  .read(selectedAddressIdProvider.notifier)
                                  .select(address.id);
                              AppSnackBar.show(
                                context,
                                'Delivering to ${address.label.title}',
                              );
                            },
                            onEdit: () => navigator.pushNamed(
                              AppRoutes.addAddress,
                              arguments: address,
                            ),
                            onDelete: () => _delete(context, ref, address),
                          );
                        },
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: PrimaryButton(
                label: 'Add new address',
                onPressed: () => navigator.pushNamed(AppRoutes.addAddress),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
