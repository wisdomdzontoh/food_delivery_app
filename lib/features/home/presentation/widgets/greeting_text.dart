/*
 * greeting_text.dart - "Hey Vishal, Good Afternoon!".
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';

/*
 * GreetingText - [now] is injectable so tests get a fixed time.
 **/
class GreetingText extends ConsumerWidget {
  const GreetingText({super.key, this.now});

  final DateTime? now;

  /*
   * partOfDay - morning before 12, afternoon before 17, then evening.
   **/
  static String partOfDay(DateTime time) {
    if (time.hour < 12) return 'Good Morning!';
    if (time.hour < 17) return 'Good Afternoon!';
    return 'Good Evening!';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(profileProvider).value?.firstName;
    final style = AppTextStyles.body.copyWith(color: AppColors.textHeading);
    return Text.rich(
      TextSpan(
        text: name == null ? 'Hey, ' : 'Hey $name, ',
        style: style,
        children: [
          TextSpan(
            text: partOfDay(now ?? DateTime.now()),
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
