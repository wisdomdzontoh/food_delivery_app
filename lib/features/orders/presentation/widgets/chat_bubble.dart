/*
 * chat_bubble.dart - one message row with avatar and time.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/orders/domain/chat_message.dart';

/*
 * ChatBubble - mine: orange, right, with read ticks; theirs: grey,
 * left, with the courier photo.
 **/
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.avatarUrl,
  });

  static const double _maxWidthFactor = 0.62;

  final ChatMessage message;
  final String avatarUrl;

  @override
  Widget build(BuildContext context) {
    final mine = message.fromMe;
    final maxWidth = MediaQuery.sizeOf(context).width * _maxWidthFactor;
    final avatar = AppNetworkImage(
      url: avatarUrl,
      width: AppSizes.avatarSm,
      height: AppSizes.avatarSm,
      borderRadius: BorderRadius.circular(AppSizes.radiusPill),
    );
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(AppSizes.radiusLg),
      topRight: const Radius.circular(AppSizes.radiusLg),
      bottomLeft: Radius.circular(mine ? AppSizes.radiusLg : 0),
      bottomRight: Radius.circular(mine ? 0 : AppSizes.radiusLg),
    );

    final bubble = Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          Formatters.clockTime(message.sentAt),
          style: AppTextStyles.label.copyWith(
            fontSize: 12,
            color: AppColors.textHint,
          ),
        ),
        const SizedBox(height: AppSizes.xs),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (mine) ...[
              Icon(
                message.read ? Icons.done_all : Icons.done,
                size: AppSizes.md,
                color: message.read ? AppColors.primary : AppColors.textHint,
                semanticLabel: message.read ? 'Read' : 'Sent',
              ),
              const SizedBox(width: AppSizes.xs),
            ],
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.sm + 4,
                ),
                decoration: BoxDecoration(
                  color: mine ? AppColors.primary : AppColors.inputFill,
                  borderRadius: radius,
                ),
                child: Text(
                  message.text,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: mine ? AppColors.white : AppColors.textHeading,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm + 2),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine) ...[avatar, const SizedBox(width: AppSizes.sm + 2)],
          Flexible(child: bubble),
          if (mine) ...[
            const SizedBox(width: AppSizes.sm + 2),
            const CircleAvatar(
              radius: AppSizes.avatarSm / 2,
              backgroundColor: AppColors.primaryPale,
              child: Icon(Icons.person, color: AppColors.primary),
            ),
          ],
        ],
      ),
    );
  }
}
