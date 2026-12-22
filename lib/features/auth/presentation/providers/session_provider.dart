/*
 * session_provider.dart - the signed-in user's id.
 * Every per-user provider (profile, orders, favourites...) watches
 * this, so signing out or switching accounts reloads them all and
 * no data from the previous user leaks onto the screen.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';

final sessionUserIdProvider = NotifierProvider<SessionUserId, String?>(
  SessionUserId.new,
);

/*
 * SessionUserId - follows the auth stream; only notifies when the id
 * actually changes (token refreshes keep the same id).
 **/
class SessionUserId extends Notifier<String?> {
  @override
  String? build() {
    final auth = ref.watch(authRepositoryProvider);
    final sub = auth.userIdChanges.listen((id) {
      if (id != state) state = id;
    });
    ref.onDispose(sub.cancel);
    return auth.currentUserId;
  }
}
