/*
 * search_screen.dart - keyword search across restaurants and dishes.
 * Empty query: recent keywords, suggestions, popular dishes.
 * Typing: debounced live results.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/core/widgets/selectable_pill.dart';
import 'package:food_delivery_app/features/cart/presentation/widgets/cart_button.dart';
import 'package:food_delivery_app/features/catalog/domain/catalog_repository.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/food_grid.dart';
import 'package:food_delivery_app/features/search/presentation/providers/recent_searches_provider.dart';
import 'package:food_delivery_app/features/search/presentation/widgets/popular_food_card.dart';
import 'package:food_delivery_app/features/search/presentation/widgets/restaurant_list_tile.dart';
import 'package:food_delivery_app/features/search/presentation/widgets/search_input.dart';

/*
 * SearchScreen - owns the text controller and the debounce timer.
 **/
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  // Wait this long after the last keystroke before searching, so we
  // do not hit the API on every letter.
  static const Duration _debounce = Duration(milliseconds: 350);

  final _controller = TextEditingController();
  Timer? _timer;
  String _query = '';

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /*
   * _onChanged - restarts the debounce timer on every keystroke.
   **/
  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  /*
   * _submit - search now and remember the keyword.
   **/
  void _submit(String value) {
    _timer?.cancel();
    ref.read(recentSearchesProvider.notifier).add(value);
    setState(() => _query = value.trim());
  }

  /*
   * _useKeyword - tapping a recent keyword fills the field.
   **/
  void _useKeyword(String keyword) {
    _controller.value = TextEditingValue(
      text: keyword,
      selection: TextSelection.collapsed(offset: keyword.length),
    );
    _submit(keyword);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'Search', actions: [CartButton()]),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.md,
                AppSizes.screenPadding,
                AppSizes.sm,
              ),
              child: SearchInput(
                controller: _controller,
                onChanged: _onChanged,
                onSubmitted: _submit,
              ),
            ),
            Expanded(
              child: _query.isEmpty
                  ? _Suggestions(onKeyword: _useKeyword)
                  : _Results(query: _query),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _Suggestions - shown before the user types.
 **/
class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.onKeyword});

  final ValueChanged<String> onKeyword;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    final restaurants = ref.watch(restaurantsProvider(null));
    final popular = ref.watch(popularFoodsProvider);

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      children: [
        if (recent.isNotEmpty) ...[
          const _Heading('Recent Keywords'),
          SizedBox(
            height: AppSizes.sizeOption,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.screenPadding,
              ),
              itemCount: recent.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSizes.sm),
              itemBuilder: (_, i) => SelectablePill(
                label: recent[i],
                selected: false,
                onTap: () => onKeyword(recent[i]),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xl),
        ],
        const _Heading('Suggested Restaurants'),
        AsyncValueView<List<Restaurant>>(
          value: restaurants,
          onRetry: () => ref.invalidate(restaurantsProvider(null)),
          data: (items) {
            final top = [...items]..sort((a, b) => b.rating.compareTo(a.rating));
            return _RestaurantColumn(restaurants: top.take(3).toList());
          },
        ),
        const SizedBox(height: AppSizes.lg),
        const _Heading('Popular Fast Food'),
        SizedBox(
          height: PopularFoodCard.height + AppSizes.xl,
          child: AsyncValueView<List<FoodItem>>(
            value: popular,
            onRetry: () => ref.invalidate(popularFoodsProvider),
            data: (foods) => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                0,
                AppSizes.screenPadding,
                AppSizes.xl,
              ),
              itemCount: foods.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSizes.md),
              itemBuilder: (_, i) => PopularFoodCard(food: foods[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/*
 * _Results - restaurants first, then a grid of matching dishes.
 **/
class _Results extends ConsumerWidget {
  const _Results({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider(query));
    return AsyncValueView<SearchResults>(
      value: results,
      onRetry: () => ref.invalidate(searchResultsProvider(query)),
      data: (data) {
        if (data.isEmpty) {
          return EmptyState(
            icon: Icons.search_off,
            title: 'No results for "$query"',
            message: 'Check the spelling or try a different dish.',
          );
        }
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            if (data.restaurants.isNotEmpty) ...[
              const SliverToBoxAdapter(child: _Heading('Restaurants')),
              SliverToBoxAdapter(
                child: _RestaurantColumn(restaurants: data.restaurants),
              ),
            ],
            if (data.foods.isNotEmpty) ...[
              const SliverToBoxAdapter(child: _Heading('Dishes')),
              SliverFoodGrid(foods: data.foods),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xl)),
          ],
        );
      },
    );
  }
}

/*
 * _RestaurantColumn - list tiles separated by thin dividers.
 **/
class _RestaurantColumn extends StatelessWidget {
  const _RestaurantColumn({required this.restaurants});

  final List<Restaurant> restaurants;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
      child: Column(
        children: [
          for (var i = 0; i < restaurants.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            RestaurantListTile(restaurant: restaurants[i]),
          ],
        ],
      ),
    );
  }
}

/*
 * _Heading - section title with standard padding.
 **/
class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        AppSizes.sm,
        AppSizes.screenPadding,
        AppSizes.md,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: AppTextStyles.sectionTitle),
      ),
    );
  }
}
