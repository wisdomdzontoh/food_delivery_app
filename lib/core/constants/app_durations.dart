/*
 * app_durations.dart - animation and timing tokens.
 * Keeping timings here means the whole app's "feel" is tuned in one place.
 **/

/*
 * AppDurations - durations shared by animations and timers.
 **/
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 300);
  static const Duration medium = Duration(milliseconds: 600);

  // Splash: sunburst fades in after a beat, then we leave the screen
  static const Duration splashBurstDelay = Duration(milliseconds: 500);
  static const Duration splashTotal = Duration(milliseconds: 2500);

  // Wait before a verification code may be re-sent (Figma: 50 s)
  static const Duration resendCooldown = Duration(seconds: 50);

  // Simulated latency for catalog reads (lists feel instant-ish)
  static const Duration demoReadDelay = Duration(milliseconds: 400);

  // Simulated latency for demo repositories (until a backend exists)
  static const Duration demoNetworkDelay = Duration(milliseconds: 1200);
}
