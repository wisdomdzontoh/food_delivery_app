/*
 * main.dart - entry point of the Food Delivery app.
 * Kept deliberately tiny: it only boots Flutter and
 * hands control to the root FoodApp widget.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/app.dart';

/*
 * main - the first function Dart executes on app launch.
 * runApp() inflates FoodApp and attaches it to the screen.
 **/
void main() {
  runApp(const FoodApp());
}