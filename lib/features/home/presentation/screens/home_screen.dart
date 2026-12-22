/*
 * home_screen.dart - the main browsing screen after sign-in.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/section_header.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/sliver_restaurant_list.dart';
import 'package:food_delivery_app/features/home/presentation/providers/home_providers.dart';
import 'package:food_delivery_app/features/home/presentation/widgets/category_chip.dart';
import 'package:food_delivery_app/features/home/presentation/widgets/greeting_text.dart';
import 'package:food_delivery_app/features/home/presentation/widgets/home_top_bar.dart';
import 'package:food_delivery_app/features/home/presentation/widgets/offer_dialog.dart';
import 'package:food_delivery_app/features/home/presentation/widgets/search_entry_field.dart';

/*
 * HomeScreen - Stateful only to schedule the one-time offer popup
 * after the first frame (dialogs cannot open during build).
 **/
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.showOffer = true});

  // Tests turn the popup off to keep the tree simple.
  final bool showOffer;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const double _chipsHeight = 84;

  /*
   * initState - addPostFrameCallback runs once the first frame is on
   * screen; a short delay lets the content appear before the popup.
   **/
  @override
  void initState() {
    super.initState();
    if (!widget.showOffer || ref.read(offerShownProvider)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted || ref.read(offerShownProvider)) return;
      ref.read(offerShownProvider.notifier).markShown();
      await OfferDialog.show(
        context,
        code: '1243CD2',
        message: 'Use the coupon to get 25% off\nyour next order',
      );
    });
  }

  /*
   * _refresh - pull-to-refresh reloads both lists.
   **/
  Future<void> _refresh() async {
    ref.invalidate(categoriesProvider);
    ref.invalidate(restaurantsProvider);
    await ref.read(categoriesProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(homeCategoryProvider);
    final restaurants = ref.watch(restaurantsProvider(selected));
    const padding = EdgeInsets.symmetric(horizontal: AppSizes.screenPadding);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _refresh,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.screenPadding - AppSizes.xs,
                  AppSizes.sm,
                  AppSizes.screenPadding - AppSizes.xs,
                  0,
                ),
                sliver: SliverToBoxAdapter(child: HomeTopBar()),
              ),
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.lg,
                  AppSizes.screenPadding,
                  AppSizes.md,
                ),
                sliver: SliverToBoxAdapter(child: GreetingText()),
              ),
              const SliverPadding(
                padding: padding,
                sliver: SliverToBoxAdapter(child: SearchEntryField()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.xl,
                  AppSizes.sm,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'All Categories',
                    onSeeAll: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.categories),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: _chipsHeight,
                  child: _CategoryChips(selectedId: selected),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.md,
                  AppSizes.sm,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Open Restaurants',
                    onSeeAll: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.category, arguments: selected),
                  ),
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
                  onRetry: () => ref.invalidate(restaurantsProvider(selected)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/*
 * _CategoryChips - horizontal list; tapping filters the restaurants.
 **/
class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({required this.selectedId});

  final String selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    return AsyncValueView<List<FoodCategory>>(
      value: categories,
      onRetry: () => ref.invalidate(categoriesProvider),
      data: (items) => ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenPadding,
          AppSizes.sm,
          AppSizes.screenPadding,
          AppSizes.md,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSizes.md),
        itemBuilder: (_, index) => CategoryChip(
          category: items[index],
          selected: items[index].id == selectedId,
          onTap: () =>
              ref.read(homeCategoryProvider.notifier).select(items[index].id),
        ),
      ),
    );
  }
}
