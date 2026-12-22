/*
 * demo_notifications.dart - sample inbox. With the backend these will
 * arrive by push (e.g. Firebase Cloud Messaging) and an inbox API.
 **/
import 'package:food_delivery_app/core/utils/image_urls.dart';
import 'package:food_delivery_app/features/notifications/domain/app_notification.dart';

/*
 * demoNotifications - built relative to [now] so "Today" is real.
 **/
List<AppNotification> demoNotifications(DateTime now) => [
  AppNotification(
    id: 'n1',
    type: NotificationType.delivery,
    title: 'Your order is on the way',
    body: 'Robert is heading to you with order #162432.',
    receivedAt: now.subtract(const Duration(minutes: 5)),
    orderId: '162432',
  ),
  AppNotification(
    id: 'n2',
    type: NotificationType.offer,
    title: '25% off pizza tonight',
    body: 'Use code 1243CD2 at Uttora Coffee House until 11 pm.',
    receivedAt: now.subtract(const Duration(hours: 2)),
    imageUrl: ImageUrls.unsplash(
      'photo-1773944052254-7ec12df45471',
      width: 300,
    ),
  ),
  AppNotification(
    id: 'n3',
    type: NotificationType.order,
    title: 'Order delivered',
    body: 'Rose Garden delivered order #242432. Enjoy your meal!',
    receivedAt: now.subtract(const Duration(hours: 3)),
    read: true,
    orderId: '242432',
  ),
  AppNotification(
    id: 'n4',
    type: NotificationType.offer,
    title: 'New: Sakura Sushi Bar',
    body: 'Fresh nigiri and rolls are now available near you.',
    receivedAt: now.subtract(const Duration(days: 1, hours: 2)),
    read: true,
    imageUrl: ImageUrls.unsplash(
      'photo-1717988732486-285ea23a6f88',
      width: 300,
    ),
  ),
  AppNotification(
    id: 'n5',
    type: NotificationType.system,
    title: 'Password changed',
    body: 'Your password was updated. Not you? Contact support.',
    receivedAt: now.subtract(const Duration(days: 4)),
    read: true,
  ),
];
