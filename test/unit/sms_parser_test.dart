import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/sms_import/domain/sms_parser.dart';

void main() {
  final parser = SmsParser();
  final received = LocalDate(2026, 11, 28);

  test('Jio confirmation with validity, expiry and transaction id', () {
    final r = parser.parse(
      'Recharge of Rs. 299.00 successful for Jio Number 9876543210 on '
      '28-Nov-2026. Plan: 2GB/day, Unlimited Voice, 100 SMS/day. '
      'Validity: 28 Days. Your plan is valid till 25-Dec-2026. '
      'Transaction ID: BR000ABC1234.',
      receivedOn: received,
    );
    expect(r.isLikelyRecharge, isTrue);
    expect(r.amountMinor!.value, 29900);
    expect(r.amountMinor!.confidence, Confidence.high);
    expect(r.currency, 'INR');
    expect(r.operatorId!.value, 'in_jio');
    expect(r.rechargeDate!.value, LocalDate(2026, 11, 28));
    expect(r.validityDays!.value, 28);
    expect(r.expiryDate!.value, LocalDate(2026, 12, 25));
    expect(r.dataAllowance, '2 GB/day');
    expect(r.callingBenefits, 'Unlimited calls');
    expect(r.smsBenefits, '100 SMS/day');
    expect(r.transactionRef, 'BR000ABC1234');
    expect(r.numberHints.single.fullDigits, '9876543210');
    expect(r.warnings, isEmpty);
  });

  test('Airtel message with numeric dates', () {
    final r = parser.parse(
      'Dear Customer, your recharge of Rs 719 is successful. Benefits: '
      'Unlimited calls, 1.5GB/day, 100 SMS/day valid for 84 days. '
      'Validity till 20/02/2027. Txn ID: 77812349901 -Airtel',
      receivedOn: received,
    );
    expect(r.operatorId!.value, 'in_airtel');
    expect(r.amountMinor!.value, 71900);
    expect(r.validityDays!.value, 84);
    expect(r.expiryDate!.value, LocalDate(2027, 2, 20));
    expect(r.expiryDate!.confidence, Confidence.high);
    expect(r.dataAllowance, '1.5 GB/day');
    expect(r.transactionRef, '77812349901');
    // The 11-digit txn id must not be mistaken for a phone number.
    expect(r.numberHints, isEmpty);
    expect(r.rechargeDate, isNull);
  });

  test('Vi message with masked number and 2-digit year', () {
    final r = parser.parse(
      'Recharge of Rs.479 done successfully on your Vi number 98XXXXXX10 on '
      '01-Dec-26. Get Unlimited calls & 1.5GB/day for 56 days.',
      receivedOn: received,
    );
    expect(r.operatorId!.value, 'in_vi');
    expect(r.amountMinor!.value, 47900);
    expect(r.rechargeDate!.value, LocalDate(2026, 12, 1));
    expect(r.validityDays!.value, 56);
    expect(r.validityDays!.confidence, Confidence.medium);
    final hint = r.numberHints.single;
    expect(hint.leading, '98');
    expect(hint.trailing, '10');
    expect(hint.matches('9876543210'), isTrue);
    expect(hint.matches('9876543299'), isFalse);
  });

  test('BSNL with ambiguous dd/mm date uses day-first and flags it', () {
    final r = parser.parse(
      'Dear Customer, Your recharge of Rs.107 for 9876543210 is successful. '
      'Validity: 35 days. Expiry date 02/01/2027.',
      receivedOn: received,
    );
    expect(r.operatorId, isNull, reason: 'BSNL not named in this message');
    expect(r.expiryDate!.value, LocalDate(2027, 1, 2));
    expect(r.expiryDate!.needsReview, isTrue);
    expect(r.validityDays!.value, 35);
  });

  test('US carrier uses month-first dates', () {
    final r = parser.parse(
      'T-Mobile: Your payment of \$50.00 was received on 11/02/2026. '
      'Your plan renews on 12/02/2026.',
      receivedOn: received,
    );
    expect(r.operatorId!.value, 'us_tmobile');
    expect(r.currency, 'USD');
    expect(r.amountMinor!.value, 5000);
    expect(r.rechargeDate!.value, LocalDate(2026, 11, 2));
    expect(r.expiryDate!.value, LocalDate(2026, 12, 2));
  });

  test('month-name date without a year picks the nearest year', () {
    final r = parser.parse(
      'Your Jio recharge of Rs 349 is successful. Plan valid till 5 Jan.',
      receivedOn: received,
    );
    expect(r.expiryDate!.value, LocalDate(2027, 1, 5));
    expect(r.expiryDate!.needsReview, isTrue);
  });

  test('unlimited / lifetime validity', () {
    final r = parser.parse(
      'Recharge of Rs 10 talktime successful. Validity: Unlimited.',
      receivedOn: received,
    );
    expect(r.noExpiry, isTrue);
    expect(r.validityDays, isNull);
  });

  test('conflicting validity and expiry produce a warning', () {
    final r = parser.parse(
      'Recharge of Rs 299 successful on 01/11/2026. Validity 28 days. '
      'Valid till 15/12/2026.',
      receivedOn: received,
    );
    expect(r.warnings, isNotEmpty);
  });

  test('non-recharge and invalid messages', () {
    final otp = parser.parse(
      'Your OTP is 482913. Do not share it.',
      receivedOn: received,
    );
    expect(otp.isLikelyRecharge, isFalse);
    expect(otp.warnings, isNotEmpty);
    expect(otp.hasAnyField, isFalse);

    final empty = parser.parse('   ', receivedOn: received);
    expect(empty.isLikelyRecharge, isFalse);

    final promo = parser.parse(
      'Get 20% cashback on your next recharge! Hurry.',
      receivedOn: received,
    );
    expect(promo.isLikelyRecharge, isFalse);
  });

  test('impossible dates are ignored instead of crashing', () {
    final r = parser.parse(
      'Recharge of Rs 199 successful. Valid till 31/02/2027.',
      receivedOn: received,
    );
    expect(r.expiryDate, isNull);
    expect(r.amountMinor!.value, 19900);
  });

  test('amount with thousands separator and rupee symbol', () {
    final r = parser.parse(
      'Payment of ₹2,999 received for your annual plan. Validity 365 days.',
      receivedOn: received,
    );
    expect(r.amountMinor!.value, 299900);
    expect(r.validityDays!.value, 365);
  });
}
