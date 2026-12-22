/*
 * demo_catalog_data.dart - sample menu used until the backend exists.
 * Photos are free-license Unsplash images (credits in CREDITS.md).
 **/
import 'package:food_delivery_app/core/utils/image_urls.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * _Photos - Unsplash photo ids, grouped by subject.
 **/
abstract final class _Photos {
  static const burgers = [
    'photo-1619810816144-68dbc1f695e8',
    'photo-1637926704492-d4e33859b0ab',
    'photo-1532022900249-74610fde3038',
    'photo-1483732594212-58fdd5ef8f31',
  ];
  static const pizzas = [
    'photo-1740162390227-0d945bc3407d',
    'photo-1773944052254-7ec12df45471',
    'photo-1671572580758-fd91620a1c6d',
    'photo-1641505395944-c79abaf61216',
  ];
  static const hotDogs = [
    'photo-1612392062093-b07f9f626f0c',
    'photo-1613482084286-41f25b486fa2',
    'photo-1581618466482-1edc3a0b9bbc',
    'photo-1619538189873-3f511db5fec6',
    'photo-1670852170507-ce389f06f812',
  ];
  static const sandwiches = [
    'photo-1469648034646-7911874fe62b',
    'photo-1684581263006-9cc59c4c0f5c',
    'photo-1709689155439-f9e97bfec7d9',
    'photo-1540713434306-58505cf1b6fc',
  ];
  static const sushi = [
    'photo-1563612116625-3012372fccce',
    'photo-1717988732486-285ea23a6f88',
    'photo-1548907368-35e5ea8cbc8a',
    'photo-1688818227320-ad3f21537fa9',
  ];
  static const pasta = [
    'photo-1600803907087-f56d462fd26b',
    'photo-1588013273468-315fd88ea34c',
    'photo-1597692493647-25bd4240a3f2',
    'photo-1622219891248-f51115d632f0',
    'photo-1611270629569-8b357cb88da9',
  ];
  static const salad = 'photo-1574400901674-b28bb483afc3';
  static const restaurants = [
    'photo-1793673498990-24dd01145c12',
    'photo-1749922217403-412f69429dc5',
    'photo-1766832255363-c9f060ade8b0',
    'photo-1764276680194-0bcbaa3eb8be',
    'photo-1536236502598-7dd171f8e852',
    'photo-1683259692515-220679cb1c6a',
    'photo-1424847651672-bf20a4b0982b',
  ];
}

/*
 * _img - card-sized URL (~400 logical px wide at 2x-3x density).
 **/
String _img(String id) => ImageUrls.unsplash(id, width: 900);

/*
 * _thumb - small URL for chips and list thumbnails.
 **/
String _thumb(String id) => ImageUrls.unsplash(id, width: 240);

/*
 * _Ing - shared ingredient lists.
 **/
abstract final class _Ing {
  static const salt = Ingredient('Salt', '🧂');
  static const chicken = Ingredient('Chicken', '🍗');
  static const onion = Ingredient('Onion', '🧅', isAllergen: true);
  static const garlic = Ingredient('Garlic', '🧄');
  static const pepper = Ingredient('Chili', '🌶️');
  static const ginger = Ingredient('Ginger', '🫚');
  static const broccoli = Ingredient('Broccoli', '🥦');
  static const orange = Ingredient('Orange', '🍊');
  static const walnut = Ingredient('Walnut', '🌰', isAllergen: true);
  static const cheese = Ingredient('Cheese', '🧀', isAllergen: true);
  static const tomato = Ingredient('Tomato', '🍅');
  static const beef = Ingredient('Beef', '🥩');
  static const lettuce = Ingredient('Lettuce', '🥬');
  static const mushroom = Ingredient('Mushroom', '🍄');
  static const fish = Ingredient('Salmon', '🐟', isAllergen: true);
  static const rice = Ingredient('Rice', '🍚');
  static const avocado = Ingredient('Avocado', '🥑');
  static const bread = Ingredient('Bread', '🍞', isAllergen: true);
  static const egg = Ingredient('Egg', '🥚', isAllergen: true);

  static const burger = [salt, beef, onion, garlic, pepper, tomato, lettuce, cheese];
  static const pizza = [salt, chicken, onion, garlic, pepper, ginger, broccoli, orange, walnut];
  static const hotDog = [salt, beef, onion, pepper, bread, tomato];
  static const sandwich = [bread, chicken, lettuce, tomato, cheese, egg];
  static const sushi = [rice, fish, avocado, ginger, salt];
  static const pasta = [salt, garlic, tomato, mushroom, cheese, pepper];
  static const salad = [lettuce, tomato, avocado, walnut, orange, broccoli];
}

const List<FoodSize> _pizzaSizes = [
  FoodSize(10),
  FoodSize(14, extraCents: 800),
  FoodSize(16, extraCents: 1400),
];

/*
 * DemoCatalogData - the data set itself.
 **/
abstract final class DemoCatalogData {
  static final List<FoodCategory> categories = [
    FoodCategory(
      id: FoodCategory.allId,
      name: 'All',
      imageUrl: _thumb(_Photos.restaurants[0]),
      startingPriceCents: 1200,
    ),
    FoodCategory(id: 'burger', name: 'Burger', imageUrl: _thumb(_Photos.burgers[0]), startingPriceCents: 4000),
    FoodCategory(id: 'pizza', name: 'Pizza', imageUrl: _thumb(_Photos.pizzas[0]), startingPriceCents: 3200),
    FoodCategory(id: 'hot-dog', name: 'Hot Dog', imageUrl: _thumb(_Photos.hotDogs[0]), startingPriceCents: 1200),
    FoodCategory(id: 'sandwich', name: 'Sandwich', imageUrl: _thumb(_Photos.sandwiches[0]), startingPriceCents: 1800),
    FoodCategory(id: 'sushi', name: 'Sushi', imageUrl: _thumb(_Photos.sushi[0]), startingPriceCents: 4500),
    FoodCategory(id: 'pasta', name: 'Pasta', imageUrl: _thumb(_Photos.pasta[0]), startingPriceCents: 2600),
    FoodCategory(id: 'salad', name: 'Salad', imageUrl: _thumb(_Photos.salad), startingPriceCents: 1500),
  ];

  static final List<Restaurant> restaurants = [
    Restaurant(
      id: 'rose-garden',
      name: 'Rose Garden Restaurant',
      tags: const ['Burger', 'Chicken', 'Rice', 'Wings'],
      description: 'Flame-grilled burgers, crispy wings and rice bowls, '
          'made to order from fresh, locally sourced ingredients.',
      imageUrls: [_img(_Photos.restaurants[0]), _img(_Photos.burgers[0]), _img(_Photos.hotDogs[1])],
      rating: 4.7,
      deliveryFeeCents: 0,
      deliveryMinutes: 20,
      categoryIds: const ['burger', 'hot-dog', 'sandwich'],
      priceTier: 2,
      offers: const {ServiceOffer.delivery, ServiceOffer.pickUp, ServiceOffer.onlinePayment},
    ),
    Restaurant(
      id: 'cafenio',
      name: 'Cafenio Coffee Club',
      tags: const ['Burger', 'Sandwich', 'Coffee'],
      description: 'A neighbourhood cafe serving stacked sandwiches, '
          'smash burgers and slow-roasted coffee all day.',
      imageUrls: [_img(_Photos.restaurants[1]), _img(_Photos.sandwiches[1]), _img(_Photos.burgers[1])],
      rating: 4.5,
      deliveryFeeCents: 0,
      deliveryMinutes: 15,
      categoryIds: const ['burger', 'sandwich'],
      priceTier: 1,
      offers: const {ServiceOffer.delivery, ServiceOffer.offer, ServiceOffer.onlinePayment},
    ),
    Restaurant(
      id: 'uttora',
      name: 'Uttora Coffee House',
      tags: const ['Pizza', 'Pasta', 'Italian'],
      description: 'Stone-baked pizzas and hand-made pasta with Italian '
          'flour, San Marzano tomatoes and fresh mozzarella.',
      imageUrls: [_img(_Photos.restaurants[2]), _img(_Photos.pizzas[1]), _img(_Photos.pasta[1])],
      rating: 4.8,
      deliveryFeeCents: 299,
      deliveryMinutes: 30,
      categoryIds: const ['pizza', 'pasta'],
      priceTier: 3,
      offers: const {ServiceOffer.delivery, ServiceOffer.pickUp},
    ),
    Restaurant(
      id: 'kaji-firm',
      name: 'Kaji Firm Kitchen',
      tags: const ['Burger', 'Hot Dog', 'Fries'],
      description: 'Street-food classics: double burgers, loaded hot dogs '
          'and hand-cut fries, cooked over charcoal.',
      imageUrls: [_img(_Photos.restaurants[3]), _img(_Photos.hotDogs[2]), _img(_Photos.burgers[2])],
      rating: 4.3,
      deliveryFeeCents: 0,
      deliveryMinutes: 25,
      categoryIds: const ['burger', 'hot-dog'],
      priceTier: 1,
      offers: const {ServiceOffer.delivery, ServiceOffer.offer},
    ),
    Restaurant(
      id: 'sakura',
      name: 'Sakura Sushi Bar',
      tags: const ['Sushi', 'Japanese', 'Ramen'],
      description: 'Nigiri, maki and sashimi rolled to order by our sushi '
          'chefs, with fish delivered fresh every morning.',
      imageUrls: [_img(_Photos.sushi[0]), _img(_Photos.sushi[1]), _img(_Photos.sushi[2])],
      rating: 4.9,
      deliveryFeeCents: 399,
      deliveryMinutes: 35,
      categoryIds: const ['sushi'],
      priceTier: 3,
      offers: const {ServiceOffer.delivery, ServiceOffer.pickUp, ServiceOffer.onlinePayment},
    ),
    Restaurant(
      id: 'spicy',
      name: 'Spicy Restaurant',
      tags: const ['Burger', 'Pizza', 'Spicy'],
      description: 'Bold flavours for heat lovers: ghost-pepper burgers, '
          'diavola pizza and our famous fire sauce.',
      imageUrls: [_img(_Photos.restaurants[5]), _img(_Photos.burgers[3]), _img(_Photos.pizzas[2])],
      rating: 4.6,
      deliveryFeeCents: 0,
      deliveryMinutes: 20,
      categoryIds: const ['burger', 'pizza'],
      priceTier: 2,
      offers: const {ServiceOffer.delivery, ServiceOffer.offer, ServiceOffer.onlinePayment},
    ),
    Restaurant(
      id: 'green-bowl',
      name: 'Green Bowl Kitchen',
      tags: const ['Salad', 'Pasta', 'Healthy'],
      description: 'Seasonal salads, grain bowls and light pasta dishes '
          'with house-made dressings.',
      imageUrls: [_img(_Photos.restaurants[6]), _img(_Photos.salad), _img(_Photos.pasta[2])],
      rating: 4.4,
      deliveryFeeCents: 199,
      deliveryMinutes: 15,
      categoryIds: const ['salad', 'pasta'],
      priceTier: 1,
      offers: const {ServiceOffer.delivery, ServiceOffer.pickUp},
    ),
  ];

  static final List<FoodItem> foods = [
    // Burgers
    _food('burger-bistro', 'Burger Bistro', 'rose-garden', 'Rose Garden', 'burger', _Photos.burgers[0], 4000, 4.7, 20, _Ing.burger,
        'Double beef patty, aged cheddar, caramelised onion and house sauce on a toasted brioche bun.'),
    _food('smokin-burger', "Smokin' Burger", 'cafenio', 'Cafenio Restaurant', 'burger', _Photos.burgers[1], 6000, 4.5, 15, _Ing.burger,
        'Hickory-smoked beef, crispy bacon, smoked gouda and BBQ glaze.'),
    _food('buffalo-burger', 'Buffalo Burgers', 'kaji-firm', 'Kaji Firm Kitchen', 'burger', _Photos.burgers[2], 7500, 4.3, 25, _Ing.burger,
        'Crispy buffalo chicken, blue-cheese slaw and pickles in a potato bun.'),
    _food('bullseye-burger', 'Bullseye Burgers', 'spicy', 'Spicy Restaurant', 'burger', _Photos.burgers[3], 9400, 4.6, 20, _Ing.burger,
        'Wagyu patty, jalape\u00f1os, pepper jack and our signature fire sauce.'),
    // Pizza
    _food('pizza-calzone', 'Pizza Calzone European', 'uttora', 'Uttora Coffee House', 'pizza', _Photos.pizzas[0], 3200, 4.7, 20, _Ing.pizza,
        'Prosciutto e funghi is a pizza variety that is topped with tomato sauce, ham and mushrooms.',
        sizes: _pizzaSizes),
    _food('margherita', 'Margherita Classica', 'uttora', 'Uttora Coffee House', 'pizza', _Photos.pizzas[1], 2800, 4.8, 30, _Ing.pizza,
        'San Marzano tomato, fior di latte, fresh basil and extra-virgin olive oil.',
        sizes: _pizzaSizes),
    _food('diavola', 'Diavola Fire', 'spicy', 'Spicy Restaurant', 'pizza', _Photos.pizzas[2], 3600, 4.6, 20, _Ing.pizza,
        'Spicy salami, chilli honey and mozzarella on a slow-proved base.',
        sizes: _pizzaSizes),
    _food('funghi', 'Prosciutto e Funghi', 'uttora', 'Uttora Coffee House', 'pizza', _Photos.pizzas[3], 3900, 4.7, 30, _Ing.pizza,
        'Cooked ham, wild mushrooms and mozzarella with a drizzle of truffle oil.',
        sizes: _pizzaSizes),
    // Hot dogs
    _food('classic-dog', 'Classic Ballpark Dog', 'kaji-firm', 'Kaji Firm Kitchen', 'hot-dog', _Photos.hotDogs[0], 1200, 4.2, 25, _Ing.hotDog,
        'All-beef frank, yellow mustard, ketchup and sweet relish.'),
    _food('chili-dog', 'Chili Cheese Dog', 'rose-garden', 'Rose Garden', 'hot-dog', _Photos.hotDogs[1], 1600, 4.5, 20, _Ing.hotDog,
        'Smoked sausage smothered in beef chili and melted cheddar.'),
    _food('loaded-dog', 'Loaded Street Dog', 'kaji-firm', 'Kaji Firm Kitchen', 'hot-dog', _Photos.hotDogs[2], 1800, 4.4, 25, _Ing.hotDog,
        'Crispy onions, pickled peppers, bacon bits and garlic mayo.'),
    _food('bratwurst', 'Grilled Bratwurst', 'rose-garden', 'Rose Garden', 'hot-dog', _Photos.hotDogs[3], 1500, 4.3, 20, _Ing.hotDog,
        'Pork bratwurst, sauerkraut and grainy mustard in a pretzel roll.'),
    // Sandwiches
    _food('club-sandwich', 'Triple Club Sandwich', 'cafenio', 'Cafenio Coffee Club', 'sandwich', _Photos.sandwiches[0], 1800, 4.4, 15, _Ing.sandwich,
        'Roast chicken, bacon, egg, lettuce and tomato on toasted sourdough.'),
    _food('grilled-cheese', 'Grilled Cheese Melt', 'cafenio', 'Cafenio Coffee Club', 'sandwich', _Photos.sandwiches[1], 1900, 4.6, 15, _Ing.sandwich,
        'Three-cheese blend pressed between buttery country bread.'),
    _food('chicken-sub', 'Crispy Chicken Sub', 'rose-garden', 'Rose Garden', 'sandwich', _Photos.sandwiches[2], 2200, 4.5, 20, _Ing.sandwich,
        'Buttermilk fried chicken, slaw and honey mustard in a toasted sub.'),
    _food('veggie-sandwich', 'Garden Veggie Stack', 'cafenio', 'Cafenio Coffee Club', 'sandwich', _Photos.sandwiches[3], 2000, 4.3, 15, _Ing.sandwich,
        'Grilled vegetables, hummus and feta on multigrain bread.'),
    // Sushi
    _food('salmon-nigiri', 'Salmon Nigiri Set', 'sakura', 'Sakura Sushi Bar', 'sushi', _Photos.sushi[0], 4800, 4.9, 35, _Ing.sushi,
        'Eight pieces of hand-pressed salmon nigiri with pickled ginger.'),
    _food('dragon-roll', 'Dragon Roll', 'sakura', 'Sakura Sushi Bar', 'sushi', _Photos.sushi[1], 5200, 4.8, 35, _Ing.sushi,
        'Shrimp tempura and cucumber topped with avocado and eel sauce.'),
    _food('maki-platter', 'Maki Platter', 'sakura', 'Sakura Sushi Bar', 'sushi', _Photos.sushi[2], 4500, 4.7, 35, _Ing.sushi,
        'A mixed platter of tuna, salmon and cucumber maki rolls.'),
    _food('sashimi-deluxe', 'Sashimi Deluxe', 'sakura', 'Sakura Sushi Bar', 'sushi', _Photos.sushi[3], 6400, 4.9, 35, _Ing.sushi,
        "Chef's selection of the day's freshest fish, thinly sliced."),
    // Pasta
    _food('carbonara', 'Spaghetti Carbonara', 'uttora', 'Uttora Coffee House', 'pasta', _Photos.pasta[0], 2600, 4.7, 30, _Ing.pasta,
        'Guanciale, egg yolk, pecorino and cracked black pepper.'),
    _food('bolognese', 'Tagliatelle Bolognese', 'uttora', 'Uttora Coffee House', 'pasta', _Photos.pasta[1], 2900, 4.8, 30, _Ing.pasta,
        'Slow-cooked beef and pork ragu over fresh egg tagliatelle.'),
    _food('pesto-pasta', 'Basil Pesto Penne', 'green-bowl', 'Green Bowl Kitchen', 'pasta', _Photos.pasta[2], 2400, 4.5, 15, _Ing.pasta,
        'Penne tossed in basil pesto with cherry tomatoes and pine nuts.'),
    _food('arrabbiata', 'Penne Arrabbiata', 'green-bowl', 'Green Bowl Kitchen', 'pasta', _Photos.pasta[3], 2300, 4.4, 15, _Ing.pasta,
        'Spicy tomato sauce with garlic, chilli and parsley.'),
    _food('lasagna', 'Baked Lasagna', 'uttora', 'Uttora Coffee House', 'pasta', _Photos.pasta[4], 3100, 4.8, 30, _Ing.pasta,
        'Layers of fresh pasta, ragu, bechamel and parmesan.'),
    // Salad
    _food('garden-salad', 'Harvest Garden Salad', 'green-bowl', 'Green Bowl Kitchen', 'salad', _Photos.salad, 1500, 4.6, 15, _Ing.salad,
        'Mixed greens, avocado, citrus, candied walnuts and lemon vinaigrette.'),
  ];

  /*
   * _food - positional helper keeps the list above readable.
   **/
  static FoodItem _food(
    String id,
    String name,
    String restaurantId,
    String restaurantName,
    String categoryId,
    String photoId,
    int priceCents,
    double rating,
    int minutes,
    List<Ingredient> ingredients,
    String description, {
    List<FoodSize> sizes = const [],
  }) {
    return FoodItem(
      id: id,
      name: name,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      categoryId: categoryId,
      description: description,
      imageUrl: _img(photoId),
      priceCents: priceCents,
      rating: rating,
      deliveryMinutes: minutes,
      sizes: sizes,
      ingredients: ingredients,
    );
  }
}
