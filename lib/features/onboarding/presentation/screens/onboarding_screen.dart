/*
 * onboarding_screen.dart - four swipeable intro pages with page dots,
 * a NEXT / GET STARTED button and a Skip link (Figma Onboarding_01..04).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/widgets/page_dots.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/onboarding/data/onboarding_content.dart';
import 'package:food_delivery_app/features/onboarding/data/prefs_onboarding_repository.dart';
import 'package:food_delivery_app/features/onboarding/presentation/widgets/onboarding_page.dart';

/*
 * OnboardingScreen - ConsumerStatefulWidget = StatefulWidget whose State
 * also gets `ref`, Riverpod's handle for reading providers.
 **/
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

/*
 * _OnboardingScreenState - owns the PageController and current index.
 **/
class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  // A controller lets code drive the PageView and read its live position.
  // Controllers hold resources, so they are disposed with the state.
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  bool get _isLastPage => _currentIndex == onboardingItems.length - 1;

  /*
   * dispose - releases the PageController.
   **/
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /*
   * _onPageChanged - called by PageView once a page settles.
   **/
  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
  }

  /*
   * _onNextPressed - turns the page, or finishes on the last page.
   **/
  void _onNextPressed() {
    if (_isLastPage) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: AppDurations.medium,
      curve: Curves.easeInOutCubic,
    );
  }

  /*
   * _finish - remembers onboarding is done (so it shows only once), then
   * replaces it with login. `mounted` guards using context after await.
   **/
  Future<void> _finish() async {
    await ref.read(onboardingRepositoryProvider).markCompleted();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  /*
   * _pageOffset - how far page [index] is from the centre, live while
   * dragging. Before the first layout the controller has no position,
   * so fall back to the settled index.
   **/
  double _pageOffset(int index) {
    final position = _pageController.hasClients
        ? _pageController.position
        : null;
    final page = position != null && position.hasContentDimensions
        ? _pageController.page ?? _currentIndex.toDouble()
        : _currentIndex.toDouble();
    return page - index;
  }

  /*
   * build - PageView fills the free space; controls stay fixed below.
   * AnimatedBuilder rebuilds each page every frame the controller moves.
   **/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppSizes.lg),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingItems.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, index) => AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, _) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.screenPadding,
                    ),
                    child: OnboardingPage(
                      item: onboardingItems[index],
                      pageOffset: _pageOffset(index),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            PageDots(
              count: onboardingItems.length,
              currentIndex: _currentIndex,
            ),
            const SizedBox(height: AppSizes.xxl),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.screenPadding,
              ),
              child: PrimaryButton(
                label: _isLastPage ? 'Get started' : 'Next',
                onPressed: _onNextPressed,
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            // Hidden on the last page, but keeps its space so the
            // button doesn't jump (maintainSize needs the other two).
            Visibility(
              visible: !_isLastPage,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: TextButton(
                onPressed: _finish,
                child: const Text('Skip'),
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
        ),
      ),
    );
  }
}
