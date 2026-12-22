/*
 * add_address_screen.dart - pick a spot on the map and fill in the
 * address details. Also used to edit an existing address.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_map.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/app_text_field.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/selectable_pill.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';

/*
 * AddAddressScreen - [initial] null = new address.
 **/
class AddAddressScreen extends ConsumerStatefulWidget {
  const AddAddressScreen({super.key, this.initial});

  final Address? initial;

  @override
  ConsumerState<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends ConsumerState<AddAddressScreen> {
  static const double _mapHeight = 295;
  // Default map centre for a new address (demo city).
  static const LatLng _fallbackCentre = LatLng(40.7580, -73.9855);

  final _formKey = GlobalKey<FormState>();
  late final _line = TextEditingController(text: widget.initial?.line);
  late final _street = TextEditingController(text: widget.initial?.street);
  late final _postCode = TextEditingController(text: widget.initial?.postCode);
  late final _apartment = TextEditingController(
    text: widget.initial?.apartment,
  );
  late AddressLabel _label = widget.initial?.label ?? AddressLabel.home;
  late LatLng _pin = widget.initial == null
      ? _fallbackCentre
      : LatLng(widget.initial!.latitude, widget.initial!.longitude);

  @override
  void dispose() {
    for (final c in [_line, _street, _postCode, _apartment]) {
      c.dispose();
    }
    super.dispose();
  }

  /*
   * _save - builds the Address (keeping the id when editing).
   **/
  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final address = Address(
      id: widget.initial?.id ??
          'addr-${DateTime.now().microsecondsSinceEpoch}',
      label: _label,
      line: _line.text.trim(),
      street: _street.text.trim(),
      postCode: _postCode.text.trim(),
      apartment: _apartment.text.trim(),
      latitude: _pin.latitude,
      longitude: _pin.longitude,
    );
    final ok = await ref.read(saveAddressProvider.notifier).save(address);
    if (!ok || !mounted) return;
    AppSnackBar.show(context, 'Address saved');
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(saveAddressProvider, context);
    final saving = ref.watch(saveAddressProvider).isLoading;
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      // Map fixed on top, form scrolls below: a map inside a scroll
      // view would fight it for vertical drags.
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            SizedBox(
              height: _mapHeight + topInset,
              child: Stack(
                children: [
                  AppMap(
                    center: _pin,
                    zoom: 16,
                    onMoved: (centre) => _pin = centre,
                  ),
                  const _CentrePin(),
                  Positioned(
                    top: topInset + AppSizes.sm,
                    left: AppSizes.screenPadding - AppSizes.xs,
                    child: CircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      background: AppColors.white,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: [
                  AppTextField(
                    label: 'Address',
                    controller: _line,
                    hintText: '3235 Royal Ln. Mesa, New Jersey 34567',
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.fullStreetAddress],
                    validator: Validators.notBlank('the address'),
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Street',
                          controller: _street,
                          hintText: 'Hason Nagar',
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: AppSizes.md - 1),
                      Expanded(
                        child: AppTextField(
                          label: 'Post code',
                          controller: _postCode,
                          hintText: '34567',
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.postalCode],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),
                  AppTextField(
                    label: 'Apartment',
                    controller: _apartment,
                    hintText: '345',
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  const Text('LABEL AS', style: AppTextStyles.label),
                  const SizedBox(height: AppSizes.md - 4),
                  Wrap(
                    spacing: AppSizes.sm + 2,
                    children: [
                      for (final label in AddressLabel.values)
                        SelectablePill(
                          label: label.title,
                          selected: _label == label,
                          onTap: () => setState(() => _label = label),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.xl),
                  PrimaryButton(
                    label: 'Save location',
                    isLoading: saving,
                    onPressed: _save,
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
 * _CentrePin - fixed pin in the map's centre; the user drags the map
 * under it (more precise than dragging a small marker).
 **/
class _CentrePin extends StatelessWidget {
  const _CentrePin();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm + 2,
                vertical: AppSizes.xs + 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.darkNavy,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Text(
                'Move to edit location',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.white,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.xs),
            const Icon(
              Icons.location_on_rounded,
              color: AppColors.primary,
              size: AppSizes.xxl,
            ),
            // Lifts the icon so its tip, not its middle, marks the spot.
            const SizedBox(height: AppSizes.xxl),
          ],
        ),
      ),
    );
  }
}
