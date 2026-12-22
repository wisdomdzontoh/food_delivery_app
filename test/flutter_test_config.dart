/*
 * flutter_test_config.dart - flutter test runs this before every test
 * file in this folder (a Flutter convention, found by its name).
 **/
import 'dart:async';

import 'package:food_delivery_app/core/widgets/app_network_image.dart';

/*
 * testExecutable - turns off network photos: tests have no internet
 * and no disk-cache plugin, so images would only produce noise.
 **/
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppNetworkImage.loadImages = false;
  await testMain();
}
