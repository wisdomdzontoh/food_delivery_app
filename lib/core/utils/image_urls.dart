/*
 * image_urls.dart - builds sized image URLs for the Unsplash CDN.
 * Asking the CDN for the exact width we draw (x device pixel ratio)
 * keeps downloads small; WebP at q75 is ~30% smaller than JPEG.
 * The real backend will return its own URLs; only demo data uses this.
 **/

/*
 * ImageUrls - free-license Unsplash photos (credits in CREDITS.md).
 **/
abstract final class ImageUrls {
  static const String _base = 'https://images.unsplash.com';

  /*
   * unsplash - [photoId] like "photo-1619810816144-68dbc1f695e8";
   * [width] in physical pixels. fit=crop keeps the aspect we lay out.
   **/
  static String unsplash(String photoId, {int width = 800}) =>
      '$_base/$photoId?w=$width&q=75&fm=webp&fit=crop';
}
