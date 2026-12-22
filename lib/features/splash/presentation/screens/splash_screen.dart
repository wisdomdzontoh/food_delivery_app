/*
 * splash_screen.dart - first screen: logo, then the sunburst fades in
 * (Figma Splash Page_01 -> _02), then we route the user onwards.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';
import 'package:food_delivery_app/features/onboarding/data/prefs_onboarding_repository.dart';
import 'package:food_delivery_app/features/onboarding/presentation/onboarding_precache.dart';
import 'package:food_delivery_app/features/splash/presentation/widgets/splash_sunburst.dart';

/*
 * SplashScreen - stateful: it changes over time (sunburst visibility)
 * and owns timers that must be cleaned up.
 **/
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

/*
 * _SplashScreenState - holds the mutable state; survives rebuilds.
 **/
class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _burstTimer;
  Timer? _exitTimer;
  bool _showBurst = false;
  bool _precached = false;

  /*
   * initState - runs once when the widget is inserted; start timers here.
   * setState() tells Flutter the state changed, so build() runs again.
   **/
  @override
  void initState() {
    super.initState();
    _burstTimer = Timer(AppDurations.splashBurstDelay, () {
      setState(() => _showBurst = true);
    });
    _exitTimer = Timer(AppDurations.splashTotal, _continue);
  }

  /*
   * didChangeDependencies - first point where context can be used for
   * lookups (precacheImage needs MediaQuery), so warm images here once.
   **/
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    precacheOnboardingImages(context);
  }

  /*
   * dispose - runs when the widget leaves the tree; cancel timers so
   * they never fire on a dead screen.
   **/
  @override
  void dispose() {
    _burstTimer?.cancel();
    _exitTimer?.cancel();
    super.dispose();
  }

  /*
   * _continue - first launch -> onboarding; signed in -> home;
   * otherwise login. Replacement means Back can't return here.
   **/
  Future<void> _continue() async {
    final onboardingDone = ref.read(onboardingRepositoryProvider).isCompleted;
    var signedIn = false;
    if (onboardingDone) {
      // Offline or a broken token must not trap the user on splash.
      try {
        signedIn = await ref.read(authRepositoryProvider).restoreSession();
      } catch (_) {
        signedIn = false;
      }
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      !onboardingDone
          ? AppRoutes.onboarding
          : (signedIn ? AppRoutes.home : AppRoutes.login),
    );
  }

  /*
   * build - sunburst behind, logo centred on top (Stack paints in order).
   * AnimatedOpacity animates whenever _showBurst flips.
   **/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedOpacity(
            opacity: _showBurst ? 1 : 0,
            duration: AppDurations.medium,
            child: const SplashSunburst(),
          ),
          Center(
            child: SvgPicture.asset(
              AppAssets.logo,
              width: AppSizes.logoWidth,
              semanticsLabel: 'Food logo',
            ),
          ),
        ],
      ),
    );
  }
}
