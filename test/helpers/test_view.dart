/*
 * test_view.dart - makes widget tests render on a phone-sized screen.
 * The default test surface is 800 x 600, which is not phone shaped.
 **/
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/*
 * usePhoneSize - 360 x 780 logical px (Galaxy A30 class device);
 * addTearDown restores the default after the test.
 **/
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
