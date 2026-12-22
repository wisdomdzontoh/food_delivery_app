/*
 * auth_scaffold.dart - shared layout of Log In, Sign Up, Forgot Password
 * and Verification: dark header with title, white rounded sheet below.
 **/
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/auth_header_pattern.dart';

/*
 * AuthScaffold - [child] is the form placed inside the white sheet.
 **/
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /*
   * build - CustomScrollView + SliverFillRemaining: the sheet fills the
   * rest of the screen when there is room, and the whole page scrolls
   * when the keyboard takes space. AnnotatedRegion turns status bar
   * icons white over the dark header.
   **/
  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.dark,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _AuthHeader(title: title, subtitle: subtitle),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.radiusSheet),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.screenPadding,
                    AppSizes.lg,
                    AppSizes.screenPadding,
                    AppSizes.lg + bottomInset,
                  ),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _AuthHeader - pattern behind a centred title and subtitle. The height
 * includes the status bar, so content is centred below it.
 **/
class _AuthHeader extends StatelessWidget {
  const _AuthHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  /*
   * build - Semantics(header: true) lets screen readers jump to titles.
   **/
  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return SizedBox(
      height: AppSizes.authHeaderHeight,
      child: Stack(
        children: [
          const Positioned.fill(child: AuthHeaderPattern()),
          Padding(
            padding: EdgeInsets.only(
              top: topInset,
              left: AppSizes.screenPadding,
              right: AppSizes.screenPadding,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.displayTitle.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textOnDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
