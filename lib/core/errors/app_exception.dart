/*
 * app_exception.dart - base type for errors the user may see.
 * Repositories convert low-level failures (HTTP, plugins, parsing) into
 * subclasses of this, so the UI only ever shows a safe [message].
 **/

/*
 * AppException - extended by feature errors such as AuthException.
 * Anything else that reaches the UI is treated as unexpected.
 **/
class AppException implements Exception {
  const AppException(this.message);

  static const String unexpectedMessage =
      'Something went wrong. Please try again.';

  final String message;

  /*
   * messageFor - the text to show for any caught [error].
   **/
  static String messageFor(Object error) =>
      error is AppException ? error.message : unexpectedMessage;

  @override
  String toString() => '$runtimeType: $message';
}
