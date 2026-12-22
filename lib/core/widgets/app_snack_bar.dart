/*
 * app_snack_bar.dart - one way to show short messages app-wide.
 **/
import 'package:material_ui/material_ui.dart';

/*
 * AppSnackBar - helpers around ScaffoldMessenger (the object that shows
 * snack bars above whichever Scaffold is visible).
 **/
abstract final class AppSnackBar {
  /*
   * show - replaces any visible snack bar with [message].
   **/
  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
