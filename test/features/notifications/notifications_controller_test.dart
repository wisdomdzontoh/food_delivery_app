/*
 * notifications_controller_test.dart - inbox rules: read flags,
 * dismiss and undo.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';
import 'package:food_delivery_app/features/notifications/data/demo_notifications.dart';
import 'package:food_delivery_app/features/notifications/data/supabase_notifications_repository.dart';
import 'package:food_delivery_app/features/notifications/domain/notifications_repository.dart';
import 'package:food_delivery_app/features/notifications/presentation/providers/notifications_controller.dart';

import '../../helpers/fakes.dart';

/*
 * main - fresh container per test, backed by an in-memory inbox.
 **/
void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(userId: 'test-user'),
        ),
        notificationsRepositoryProvider.overrideWithValue(
          MemoryNotificationsRepository(demoNotifications(DateTime.now())),
        ),
      ],
    );
    // Start the inbox stream and let its first event arrive.
    container.read(notificationsProvider);
    await Future<void>.delayed(Duration.zero);
  });
  tearDown(() => container.dispose());

  NotificationsController controller() =>
      container.read(notificationsProvider.notifier);

  test('markAllRead clears the unread count', () {
    expect(container.read(unreadNotificationsProvider), greaterThan(0));
    controller().markAllRead();
    expect(container.read(unreadNotificationsProvider), 0);
  });

  test('dismiss then restore puts the item back in place', () {
    final before = container.read(notificationsProvider);
    final removed = controller().dismiss(before[1].id);

    expect(removed, isNotNull);
    expect(container.read(notificationsProvider), hasLength(before.length - 1));

    controller().restore(removed!.$1, removed.$2);
    expect(
      container.read(notificationsProvider).map((n) => n.id),
      before.map((n) => n.id),
    );
  });

  test('dismissing an unknown id does nothing', () {
    expect(controller().dismiss('missing'), isNull);
  });
}
