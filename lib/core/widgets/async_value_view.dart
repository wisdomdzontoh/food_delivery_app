/*
 * async_value_view.dart - renders a FutureProvider's AsyncValue:
 * spinner while loading, EmptyState with Retry on error, else data.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';

/*
 * AsyncValueView - one place for loading/error UI so every list screen
 * behaves the same. [onRetry] usually calls ref.invalidate(provider).
 **/
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  /*
   * build - `switch` on the sealed AsyncValue: the compiler checks
   * that every state is handled. Keeps old data while refreshing.
   **/
  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncValue(:final value?) => data(value),
      AsyncError(:final error) => EmptyState(
          icon: Icons.wifi_off_rounded,
          title: 'Could not load',
          message: AppException.messageFor(error),
          actionLabel: 'Retry',
          onAction: onRetry,
        ),
      _ => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
    };
  }
}
