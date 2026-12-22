/*
 * home_providers.dart - small UI state owned by the Home screen.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/catalog/domain/category.dart';

/*
 * homeCategoryProvider - the highlighted category chip. Kept outside
 * the widget so it survives leaving and returning to Home.
 **/
final homeCategoryProvider = NotifierProvider<HomeCategory, String>(
  HomeCategory.new,
);

/*
 * offerShownProvider - the promo popup appears once per app session.
 **/
final offerShownProvider = NotifierProvider<OfferShown, bool>(OfferShown.new);

/*
 * HomeCategory - starts on "All".
 **/
class HomeCategory extends Notifier<String> {
  @override
  String build() => FoodCategory.allId;

  void select(String id) => state = id;
}

/*
 * OfferShown - flips to true after the popup was displayed.
 **/
class OfferShown extends Notifier<bool> {
  @override
  bool build() => false;

  void markShown() => state = true;
}
