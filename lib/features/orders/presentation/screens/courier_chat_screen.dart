/*
 * courier_chat_screen.dart - message the courier about the delivery.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/orders/presentation/providers/chat_controller.dart';
import 'package:food_delivery_app/features/orders/presentation/widgets/chat_bubble.dart';

/*
 * CourierChatScreen - list scrolls to the newest message on change.
 **/
class CourierChatScreen extends ConsumerStatefulWidget {
  const CourierChatScreen({super.key, required this.courier});

  final Courier courier;

  @override
  ConsumerState<CourierChatScreen> createState() => _CourierChatScreenState();
}

class _CourierChatScreenState extends ConsumerState<CourierChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    ref.read(chatProvider.notifier).send(_input.text);
    _input.clear();
  }

  /*
   * _scrollToEnd - after the new frame, so the new bubble has a size.
   **/
  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: AppDurations.fast,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider);
    ref.listen(chatProvider, (_, _) => _scrollToEnd());

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: widget.courier.name,
              leading: CircleIconButton(
                icon: Icons.close,
                tooltip: 'Close chat',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPadding,
                  vertical: AppSizes.md,
                ),
                itemCount: messages.length,
                itemBuilder: (_, i) => ChatBubble(
                  key: ValueKey(messages[i].id),
                  message: messages[i],
                  avatarUrl: widget.courier.photoUrl,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.sm,
                AppSizes.screenPadding,
                AppSizes.md,
              ),
              child: TextField(
                controller: _input,
                textInputAction: TextInputAction.send,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _send(),
                style: AppTextStyles.input,
                decoration: InputDecoration(
                  hintText: 'Write something',
                  prefixIcon: const Icon(
                    Icons.sentiment_satisfied_alt,
                    color: AppColors.iconMuted,
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(AppSizes.sm),
                    child: CircleIconButton(
                      icon: Icons.send_rounded,
                      tooltip: 'Send',
                      size: AppSizes.avatarSm + 2,
                      background: AppColors.primaryPale,
                      foreground: AppColors.primary,
                      onPressed: _send,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
