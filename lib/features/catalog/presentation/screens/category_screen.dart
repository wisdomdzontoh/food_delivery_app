/*
 * category_screen.dart - "Food - Burgers": popular dishes of one
 * category plus the restaurants serving it, with a filter.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_back_button.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/core/widgets/section_header.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/domain/filter_options.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/category_picker_sheet.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/filter_dialog.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/food_grid.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/sliver_restaurant_list.dart';

/*
 * CategoryScreen - the category can be switched in place, so the
 * current id is local state seeded from the route argument.
 **/
class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  late String _categoryId = widget.categoryId;
  FilterOptions _filter = FilterOptions.none;

  /*
   * _pickCategory - bottom sheet; resets filters for the new list.
   **/
  Future<void> _pickCategory(List<FoodCategory> categories) async {
    final id = await CategoryPickerSheet.show(
      context,
      categories: categories,
      selectedId: _categoryId,
    );
    if (id != null && mounted) {
      setState(() {
        _categoryId = id;
        _filter = FilterOptions.none;
      });
    }
  }

  /*
   * _openFilter - applies the dialog's result, if any.
   **/
  Future<void> _openFilter() async {
    final result = await FilterDialog.show(context, initial: _filter);
    if (result != null && mounted) setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final category = categories
        .where((c) => c.id == _categoryId)
        .firstOrNull;
    final name = category?.name ?? 'All';
    final FoodQuery query = (categoryId: _categoryId, restaurantId: null);
    final foods = ref.watch(foodsProvider(query));
    final restaurants = ref.watch(restaurantsProvider(_categoryId));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: null,
              actions: [
                CircleIconButton(
                  icon: Icons.search,
                  tooltip: 'Search',
                  background: AppColors.darkNavy,
                  foreground: AppColors.white,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.search),
                ),
                const SizedBox(width: AppSizes.sm),
                Badge(
                  isLabelVisible: !_filter.isEmpty,
                  backgroundColor: AppColors.primary,
                  smallSize: AppSizes.sm + 2,
                  child: CircleIconButton(
                    icon: Icons.tune,
                    tooltip: 'Filter',
                    onPressed: _openFilter,
                  ),
                ),
              ],
              // The category switcher takes the title slot.
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppBackButton(),
                  const SizedBox(width: AppSizes.md),
                  _CategoryPill(
                    name: name,
                    onTap: categories.isEmpty
                        ? null
                        : () => _pickCategory(categories),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.md,
                      AppSizes.screenPadding,
                      AppSizes.md,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        category == null || category.isAll
                            ? 'Popular Dishes'
                            : 'Popular ${name}s',
                        style: AppTextStyles.sectionTitle,
                      ),
                    ),
                  ),
                  _FoodsSliver(
                    value: foods,
                    filter: _filter,
                    onRetry: () => ref.invalidate(foodsProvider(query)),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.xl,
                      AppSizes.sm,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(title: 'Open Restaurants'),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.sm,
                      AppSizes.screenPadding,
                      AppSizes.xl,
                    ),
                    sliver: SliverRestaurantList(
                      value: restaurants,
                      filter: _filter.matchesRestaurant,
                      onRetry: () =>
                          ref.invalidate(restaurantsProvider(_categoryId)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _CategoryPill - outlined "BURGER v" switcher.
 **/
class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.name, required this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textHeading,
        side: const BorderSide(color: AppColors.border),
        shape: const StadiumBorder(),
        minimumSize: const Size(0, AppSizes.iconButton),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.md + 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name.toUpperCase(),
            style: AppTextStyles.caption.copyWith(color: AppColors.textHeading),
          ),
          const SizedBox(width: AppSizes.sm),
          const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.primary,
            size: AppSizes.md + AppSizes.xs,
          ),
        ],
      ),
    );
  }
}

/*
 * _FoodsSliver - grid with loading/empty handling, filter applied.
 **/
class _FoodsSliver extends StatelessWidget {
  const _FoodsSliver({
    required this.value,
    required this.filter,
    required this.onRetry,
  });

  final AsyncValue<List<FoodItem>> value;
  final FilterOptions filter;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final loaded = value.value;
    if (loaded == null) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: AppSizes.restaurantImageHeight * 2,
          child: AsyncValueView<List<FoodItem>>(
            value: value,
            onRetry: onRetry,
            data: (_) => const SizedBox.shrink(),
          ),
        ),
      );
    }
    final foods = loaded.where(filter.matchesFood).toList();
    if (foods.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.lg),
          child: Text(
            'No dishes match these filters.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
        ),
      );
    }
    return SliverFoodGrid(foods: foods);
  }
}
