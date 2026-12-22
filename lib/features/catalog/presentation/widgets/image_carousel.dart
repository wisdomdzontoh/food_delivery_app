/*
 * image_carousel.dart - swipeable header photos with page dots
 * (Restaurant View).
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/page_dots.dart';

/*
 * ImageCarousel - the first page is wrapped in [heroTag] so the card
 * photo from the previous screen flies into place.
 **/
class ImageCarousel extends StatefulWidget {
  const ImageCarousel({
    super.key,
    required this.urls,
    required this.height,
    this.heroTag,
    this.semanticLabel,
  });

  final List<String> urls;
  final double height;
  final String? heroTag;
  final String? semanticLabel;

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppSizes.xl),
      ),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: widget.urls.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) {
                final image = AppNetworkImage(
                  url: widget.urls[i],
                  width: double.infinity,
                  height: widget.height,
                  semanticLabel: widget.semanticLabel,
                );
                return i == 0 && widget.heroTag != null
                    ? Hero(tag: widget.heroTag!, child: image)
                    : image;
              },
            ),
            if (widget.urls.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSizes.md,
                child: Center(
                  child: PageDots(
                    count: widget.urls.length,
                    currentIndex: _page,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
