/*
 * async_action_notifier.dart - base class for "do one async thing"
 * controllers (submit a form, resend a code, ...).
 * State is AsyncValue<void>: AsyncData = idle/done, AsyncLoading =
 * running, AsyncError = failed. Screens render whichever it is.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/*
 * AsyncActionNotifier - subclasses add intention-named methods
 * (e.g. signIn) that delegate to [run].
 **/
abstract class AsyncActionNotifier extends AsyncNotifier<void> {
  /*
   * build - nothing to load up front: initial state is AsyncData(null).
   **/
  @override
  FutureOr<void> build() {}

  /*
   * run - sets loading, runs [action], stores success or error.
   * AsyncValue.guard turns a thrown error into AsyncError instead of
   * crashing. Returns true on success. Ignores calls while running.
   **/
  Future<bool> run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    // The screen may have closed while we waited.
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }
}
