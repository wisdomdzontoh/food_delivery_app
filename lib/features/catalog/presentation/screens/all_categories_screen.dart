/*
 * all_categories_screen.dart - "See All" categories as photo tiles
 * with a starting price (Home V.2 card style).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_shadows.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/cart/presentation/widgets/cart_button.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/catalog_providers.dart';

/*
 * AllCategoriesScreen - 2-column grid; "All" is skipped (it is a
 * filter, not a category you browse).
 **/
class AllCategoriesScreen extends ConsumerWidget {
  const AllCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(
              title: 'All Categories',
              actions: [CartButton()],
            ),
            Expanded(
              child: AsyncValueView<List<FoodCategory>>(
                value: ref.watch(categoriesProvider),
                onRetry: () => ref.invalidate(categoriesProvider),
                data: (all) {
                  final items = all.where((c) => !c.isAll).toList();
                  return GridView.builder(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: AppSizes.lg,
                          crossAxisSpacing: AppSizes.md + AppSizes.xs,
                          childAspectRatio: 0.82,
                        ),
                    itemBuilder: (_, i) => _CategoryTile(category: items[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _CategoryTile - photo, name, "Starting $70".
 **/
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final FoodCategory category;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.radiusSheet);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.category, arguments: category.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.sm + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppNetworkImage(
                    url: category.imageUrl,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    semanticLabel: category.name,
                  ),
                ),
                const SizedBox(height: AppSizes.sm + 2),
                Text(category.name, style: AppTextStyles.cardTitle),
                const SizedBox(height: AppSizes.xs),
                Text.rich(
                  TextSpan(
                    text: 'Starting  ',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textBody,
                    ),
                    children: [
                      TextSpan(
                        text: Formatters.money(category.startingPriceCents),
                        style: AppTextStyles.price.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
