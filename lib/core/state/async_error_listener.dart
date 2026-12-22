/*
 * async_error_listener.dart - shows a snack bar whenever an async
 * action provider fails. One helper instead of the same listener
 * copied into every form screen.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 moved less common types (like ProviderListenable) here.
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';

/*
 * AsyncErrorListener - extension: adds a method to WidgetRef, so
 * screens call ref.listenForErrors(provider, context) in build().
 **/
extension AsyncErrorListener on WidgetRef {
  /*
   * listenForErrors - ref.listen fires once per state change (unlike
   * watch, it never rebuilds), the right tool for side effects.
   **/
  void listenForErrors(
    ProviderListenable<AsyncValue<void>> provider,
    BuildContext context,
  ) {
    listen(provider, (previous, next) {
      if (next is AsyncError) {
        AppSnackBar.show(context, AppException.messageFor(next.error));
      }
    });
  }
}
