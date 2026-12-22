/*
 * app_notification.dart - one item in the notification inbox.
 **/

/*
 * NotificationType - decides the icon and where a tap leads.
 **/
enum NotificationType { order, delivery, offer, system }

/*
 * AppNotification - immutable; [orderId] links order/delivery items
 * to Tracking, [imageUrl] shows a photo on offers.
 **/
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.read = false,
    this.orderId,
    this.imageUrl,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime receivedAt;
  final bool read;
  final String? orderId;
  final String? imageUrl;

  AppNotification markRead() => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    receivedAt: receivedAt,
    read: true,
    orderId: orderId,
    imageUrl: imageUrl,
  );
}
