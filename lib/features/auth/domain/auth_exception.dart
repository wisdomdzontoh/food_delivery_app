/*
 * auth_exception.dart - errors raised by authentication.
 * Repositories translate backend/network errors into this, so the UI
 * only ever handles a user-presentable message.
 **/
import 'package:food_delivery_app/core/errors/app_exception.dart';

/*
 * AuthException - an AppException specific to auth flows.
 **/
class AuthException extends AppException {
  const AuthException(super.message);
}
