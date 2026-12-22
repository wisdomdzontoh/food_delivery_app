/*
 * supabase_guard.dart - turns Supabase / network failures into
 * AppException with a message that is safe to show.
 **/
import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';

/*
 * supabaseGuard - wrap every repository call:
 *   return supabaseGuard(() => client.from('x').select());
 **/
Future<T> supabaseGuard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on AppException {
    rethrow;
  } on sb.AuthRetryableFetchException {
    // Auth request never reached the server.
    throw const AuthException(_offline);
  } on sb.AuthException catch (e) {
    throw AuthException(_authMessage(e));
  } on sb.PostgrestException catch (e) {
    throw AppException(_dbMessage(e));
  } on SocketException {
    throw const AppException(_offline);
  } on TimeoutException {
    throw const AppException(_offline);
  }
}

const String _offline =
    'No internet connection. Check your network and try again.';

/*
 * _dbMessage - P0001 is `raise exception` in our SQL functions: those
 * messages are written for users. Anything else stays generic.
 **/
String _dbMessage(sb.PostgrestException e) {
  if (e.code == 'P0001') return e.message;
  if (e.code == '42501') return 'You are not allowed to do that.';
  if (e.code == '23505') return 'That already exists.';
  return AppException.unexpectedMessage;
}

/*
 * _authMessage - Supabase error codes -> friendly text.
 **/
String _authMessage(sb.AuthException e) {
  return switch (e.code) {
    'invalid_credentials' => 'Incorrect email or password',
    'email_not_confirmed' =>
      'Please confirm your email first - check your inbox.',
    'user_already_exists' ||
    'email_exists' => 'An account with this email already exists',
    'weak_password' => 'Please choose a stronger password',
    'otp_expired' => 'That code is incorrect or has expired',
    'over_email_send_rate_limit' ||
    'over_request_rate_limit' =>
      'Too many attempts. Please wait a minute and try again.',
    'same_password' => 'Your new password must be different',
    _ => e.message.isNotEmpty ? e.message : AppException.unexpectedMessage,
  };
}
