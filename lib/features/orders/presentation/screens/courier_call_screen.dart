/*
 * courier_call_screen.dart - in-app voice call UI with the courier.
 * The audio itself will come from the calling SDK chosen with the
 * backend (e.g. Twilio/Agora); this screen only drives its state.
 **/
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * CourierCallScreen - "Connecting..." then a running call timer.
 **/
class CourierCallScreen extends StatefulWidget {
  const CourierCallScreen({super.key, required this.courier});

  final Courier courier;

  @override
  State<CourierCallScreen> createState() => _CourierCallScreenState();
}

class _CourierCallScreenState extends State<CourierCallScreen> {
  static const double _endButton = 72;

  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _connected = false;
  bool _muted = false;
  bool _speaker = false;

  /*
   * initState - simulates the other side answering after 2 s.
   **/
  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _connected = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _status {
    if (!_connected) return 'Connecting......';
    final m = _elapsed.inMinutes.toString().padLeft(2, '0');
    final s = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final courier = widget.courier;
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: Stack(
        children: [
          // Courier photo, darkened, as the backdrop.
          Positioned.fill(
            child: Opacity(
              opacity: 0.35,
              child: AppNetworkImage(url: courier.photoUrl),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.radiusSheet + AppSizes.md),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.lg,
                    AppSizes.lg,
                    AppSizes.lg,
                    AppSizes.xl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppNetworkImage(
                        url: courier.photoUrl,
                        width: AppSizes.avatarLg + 5,
                        height: AppSizes.avatarLg + 5,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusPill * 2,
                        ),
                        semanticLabel: 'Photo of ${courier.name}',
                      ),
                      const SizedBox(height: AppSizes.md),
                      Text(
                        courier.name,
                        style: AppTextStyles.sectionTitle.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _status,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.xl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _ToggleButton(
                            icon: _muted ? Icons.mic_off : Icons.mic,
                            label: _muted ? 'Unmute' : 'Mute',
                            active: _muted,
                            onPressed: () => setState(() => _muted = !_muted),
                          ),
                          IconButton(
                            tooltip: 'End call',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.call_end,
                              size: AppSizes.xl,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.callEnd,
                              foregroundColor: AppColors.white,
                              fixedSize: const Size.square(_endButton),
                            ),
                          ),
                          _ToggleButton(
                            icon: Icons.volume_up,
                            label: _speaker ? 'Speaker off' : 'Speaker',
                            active: _speaker,
                            onPressed: () =>
                                setState(() => _speaker = !_speaker),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/*
 * _ToggleButton - grey circle that fills orange when on.
 **/
class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      isSelected: active,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: active ? AppColors.primary : AppColors.inputFill,
        foregroundColor: active ? AppColors.white : AppColors.textHeading,
        fixedSize: const Size.square(AppSizes.sizeOption),
      ),
    );
  }
}
