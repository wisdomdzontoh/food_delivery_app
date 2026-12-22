/*
 * order.dart - a placed order and its delivery progress.
 **/

/*
 * GeoPoint - latitude/longitude pair (a record: value equality free).
 **/
typedef GeoPoint = ({double lat, double lng});

/*
 * OrderStatus - lifecycle; ongoing orders show TRACK / CANCEL,
 * finished ones show RATE / RE-ORDER.
 **/
enum OrderStatus {
  ongoing('Ongoing'),
  completed('Completed'),
  canceled('Canceled');

  const OrderStatus(this.label);

  final String label;

  bool get isFinished => this != OrderStatus.ongoing;
}

/*
 * TrackingStep - the four tracking milestones, in order.
 **/
enum TrackingStep {
  received('Your order has been received'),
  preparing('The restaurant is preparing your food'),
  pickedUp('Your order has been picked up for delivery'),
  arriving('Order arriving soon!');

  const TrackingStep(this.message);

  final String message;
}

/*
 * OrderLine - "2x Burger".
 **/
class OrderLine {
  const OrderLine({required this.name, required this.quantity});

  final String name;
  final int quantity;
}

/*
 * Courier - the rider assigned to an order.
 **/
class Courier {
  const Courier({
    required this.name,
    required this.phone,
    required this.photoUrl,
  });

  final String name;
  final String phone;
  final String photoUrl;
}

/*
 * Order - immutable snapshot from the server.
 * [category] is the Figma label above each card ("Food", "Drink").
 **/
class Order {
  const Order({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.imageUrl,
    required this.category,
    required this.lines,
    required this.totalCents,
    required this.placedAt,
    required this.status,
    this.step = TrackingStep.received,
    this.etaMinutes = 20,
    this.courier,
    this.route = const [],
  });

  final String id;
  final String restaurantId;
  final String restaurantName;
  final String imageUrl;
  final String category;
  final List<OrderLine> lines;
  final int totalCents;
  final DateTime placedAt;
  final OrderStatus status;
  final TrackingStep step;
  final int etaMinutes;
  final Courier? courier;
  // Restaurant -> customer path for the tracking map (first = pickup).
  final List<GeoPoint> route;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  // "#162432" as printed on order cards.
  String get reference => '#$id';

  /*
   * copyWith - status and tracking change as the order progresses.
   **/
  Order copyWith({OrderStatus? status, TrackingStep? step, int? etaMinutes}) {
    return Order(
      id: id,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      imageUrl: imageUrl,
      category: category,
      lines: lines,
      totalCents: totalCents,
      placedAt: placedAt,
      status: status ?? this.status,
      step: step ?? this.step,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      courier: courier,
      route: route,
    );
  }
}
