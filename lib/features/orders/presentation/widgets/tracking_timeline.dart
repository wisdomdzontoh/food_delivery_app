/*
 * tracking_timeline.dart - the four delivery steps with check marks.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * TrackingTimeline - steps before [current] are done (orange check),
 * the current one shows a small spinner, later ones are grey.
 **/
class TrackingTimeline extends StatelessWidget {
  const TrackingTimeline({super.key, required this.current});

  final TrackingStep current;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final step in TrackingStep.values)
          _StepRow(
            step: step,
            state: step.index < current.index
                ? _StepState.done
                : (step == current ? _StepState.active : _StepState.pending),
            isLast: step == TrackingStep.values.last,
          ),
      ],
    );
  }
}

enum _StepState { done, active, pending }

/*
 * _StepRow - dot + connector line + message.
 **/
class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.state,
    required this.isLast,
  });

  static const double _dot = 18;

  final TrackingStep step;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final reached = state != _StepState.pending;
    final color = reached ? AppColors.primary : AppColors.iconMuted;
    return Semantics(
      label: '${step.message}, ${state.name}',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    color: state == _StepState.done ? color : AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: switch (state) {
                    _StepState.done => const Icon(
                        Icons.check,
                        size: 11,
                        color: AppColors.white,
                      ),
                    _StepState.active => const Padding(
                        padding: EdgeInsets.all(3),
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: AppColors.primary,
                        ),
                      ),
                    _StepState.pending => null,
                  },
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: state == _StepState.done
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.lg),
                child: Text(
                  step.message,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: reached ? AppColors.primary : AppColors.textHint,
                    fontWeight: state == _StepState.active
                        ? FontWeight.w700
                        : FontWeight.w400,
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
