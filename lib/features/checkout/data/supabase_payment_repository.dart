/*
 * supabase_payment_repository.dart - saved card METADATA in
 * public.saved_cards (brand, last 4, expiry, holder).
 * The full number and CVC are only checked on the device and never
 * leave it. Going live: send them to Stripe's SDK, store its token.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => SupabasePaymentRepository(ref.watch(supabaseClientProvider)),
);

/*
 * SupabasePaymentRepository - RLS keeps each user's cards private.
 **/
class SupabasePaymentRepository implements PaymentRepository {
  const SupabasePaymentRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<SavedCard>> savedCards() => supabaseGuard(() async {
    final rows = await _client.from('saved_cards').select().order('created_at');
    return rows.map(_card).toList();
  });

  /*
   * addCard - brand from the first digit (4 = Visa, else Mastercard).
   **/
  @override
  Future<SavedCard> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvc,
  }) => supabaseGuard(() async {
    final digits = number.replaceAll(' ', '');
    final row = await _client
        .from('saved_cards')
        .insert({
          'brand': digits.startsWith('4')
              ? PaymentMethodType.visa.name
              : PaymentMethodType.mastercard.name,
          'holder_name': holderName.trim(),
          'last4': digits.substring(digits.length - 4),
          'expiry': expiry,
          'test_decline': digits == PaymentRepository.declineTestCard,
        })
        .select()
        .single();
    return _card(row);
  });

  @override
  Future<void> removeCard(String cardId) => supabaseGuard(
    () => _client.from('saved_cards').delete().eq('id', cardId),
  );

  static SavedCard _card(Map<String, dynamic> row) => SavedCard(
    id: row['id'] as String,
    brand: PaymentMethodType.values.byName(row['brand'] as String),
    holderName: row['holder_name'] as String,
    last4: row['last4'] as String,
    expiry: row['expiry'] as String,
  );
}
