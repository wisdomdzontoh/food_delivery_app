/*
 * placeholder_screen.dart - TEMPORARY stand-in for screens not built yet.
 * Lets navigation be wired end-to-end before each screen exists.
 **/
import 'package:material_ui/material_ui.dart';

/*
 * PlaceholderScreen - shows the name of the route that was requested.
 **/
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.routeName});

  final String routeName;

  /*
   * build - centred route name using the theme's section title style.
   **/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Coming soon: $routeName',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
