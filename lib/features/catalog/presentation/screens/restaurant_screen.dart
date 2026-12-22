/*
 * restaurant_screen.dart - "Restaurant View": photo carousel, info,
 * menu tabs per category and the dish grid.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_back_button.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/meta_info_row.dart';
import 'package:food_delivery_app/core/widgets/selectable_pill.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/domain/filter_options.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/filter_dialog.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/food_grid.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/image_carousel.dart';

/*
 * RestaurantScreen - loads restaurant and its dishes in parallel.
 **/
class RestaurantScreen extends ConsumerWidget {
  const RestaurantScreen({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurant = ref.watch(restaurantProvider(restaurantId));
    if (!restaurant.hasValue) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.md),
                  child: AppBackButton(),
                ),
              ),
              Expanded(
                child: AsyncValueView<Restaurant>(
                  value: restaurant,
                  onRetry: () =>
                      ref.invalidate(restaurantProvider(restaurantId)),
                  data: (_) => const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(body: _RestaurantBody(restaurant: restaurant.requireValue));
  }
}

/*
 * _RestaurantBody - Stateful for the selected menu tab and filters.
 **/
class _RestaurantBody extends ConsumerStatefulWidget {
  const _RestaurantBody({required this.restaurant});

  final Restaurant restaurant;

  @override
  ConsumerState<_RestaurantBody> createState() => _RestaurantBodyState();
}

class _RestaurantBodyState extends ConsumerState<_RestaurantBody> {
  String _tab = FoodCategory.allId;
  FilterOptions _filter = FilterOptions.none;

  Future<void> _openFilter() async {
    final result = await FilterDialog.show(
      context,
      initial: _filter,
      showOffers: false, // offers describe restaurants, not dishes
    );
    if (result != null && mounted) setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;
    final FoodQuery query = (categoryId: null, restaurantId: restaurant.id);
    final foods = ref.watch(foodsProvider(query));
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final tabs = [
      for (final c in categories)
        if (restaurant.categoryIds.contains(c.id)) c,
    ];
    final topInset = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ImageCarousel(
                urls: restaurant.imageUrls,
                height: AppSizes.detailHeaderHeight + topInset,
                heroTag: 'restaurant-${restaurant.id}',
                semanticLabel: restaurant.name,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              sliver: SliverList.list(
                children: [
                  MetaInfoRow(
                    rating: restaurant.rating,
                    deliveryFeeCents: restaurant.deliveryFeeCents,
                    deliveryMinutes: restaurant.deliveryMinutes,
                  ),
                  const SizedBox(height: AppSizes.md),
                  Text(
                    restaurant.name,
                    style: AppTextStyles.sectionTitle.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    restaurant.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textHint,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: AppSizes.sizeOption,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.screenPadding,
                  ),
                  children: [
                    for (final tab in [null, ...tabs]) ...[
                      SelectablePill(
                        label: tab?.name ?? 'All',
                        selected: (tab?.id ?? FoodCategory.allId) == _tab,
                        onTap: () => setState(
                          () => _tab = tab?.id ?? FoodCategory.allId,
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm + 2),
                    ],
                  ],
                ),
              ),
            ),
            ..._menu(foods, tabs, query),
            const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xl)),
          ],
        ),
        Positioned(
          top: topInset + AppSizes.sm,
          left: AppSizes.screenPadding - AppSizes.xs,
          right: AppSizes.screenPadding - AppSizes.xs,
          child: Row(
            children: [
              CircleIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                background: AppColors.white,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const Spacer(),
              Badge(
                isLabelVisible: !_filter.isEmpty,
                backgroundColor: AppColors.primary,
                smallSize: AppSizes.sm + 2,
                child: CircleIconButton(
                  icon: Icons.tune,
                  tooltip: 'Filter dishes',
                  background: AppColors.white,
                  onPressed: _openFilter,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /*
   * _menu - heading "Burger (4)" and the filtered grid.
   **/
  List<Widget> _menu(
    AsyncValue<List<FoodItem>> value,
    List<FoodCategory> tabs,
    FoodQuery query,
  ) {
    final all = value.value;
    if (all == null) {
      return [
        SliverToBoxAdapter(
          child: SizedBox(
            height: AppSizes.restaurantImageHeight * 2,
            child: AsyncValueView<List<FoodItem>>(
              value: value,
              onRetry: () => ref.invalidate(foodsProvider(query)),
              data: (_) => const SizedBox.shrink(),
            ),
          ),
        ),
      ];
    }
    final foods = [
      for (final f in all)
        if ((_tab == FoodCategory.allId || f.categoryId == _tab) &&
            _filter.matchesFood(f))
          f,
    ];
    final tabName = tabs.where((c) => c.id == _tab).firstOrNull?.name ?? 'Menu';
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenPadding,
          AppSizes.xl,
          AppSizes.screenPadding,
          AppSizes.md,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            '$tabName (${foods.length})',
            style: AppTextStyles.sectionTitle,
          ),
        ),
      ),
      if (foods.isEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.lg),
            child: Text(
              'No dishes match these filters.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ),
        )
      else
        SliverFoodGrid(foods: foods),
    ];
  }
}
