import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/utilities/phone_utils.dart';
import 'package:simkeeper/features/countries/data/country_catalogue.dart';

void main() {
  group('validation and E.164 normalisation', () {
    test('Indian mobile in several input styles', () {
      for (final input in [
        '9876543210',
        '98765 43210',
        '098765-43210',
        '+91 98765 43210',
        '0091 9876543210',
      ]) {
        final v = PhoneUtils.validate(input, 'IN');
        expect(v.isValid, isTrue, reason: input);
        expect(v.e164, '+919876543210', reason: input);
        expect(v.isMobile, isTrue, reason: input);
      }
    });

    test('international numbers', () {
      expect(PhoneUtils.validate('(202) 555-0123', 'US').e164, '+12025550123');
      expect(PhoneUtils.validate('07400 123456', 'GB').e164, '+447400123456');
      expect(PhoneUtils.validate('0412 345 678', 'AU').e164, '+61412345678');
      expect(PhoneUtils.validate('06 12 34 56 78', 'FR').e164, '+33612345678');
      expect(PhoneUtils.validate('050 123 4567', 'AE').e164, '+971501234567');
    });

    test('a + number overrides the selected country', () {
      final v = PhoneUtils.validate('+44 7400 123456', 'IN');
      expect(v.e164, '+447400123456');
    });

    test('invalid input is rejected with a message', () {
      expect(PhoneUtils.validate('', 'IN').error, isNotNull);
      expect(PhoneUtils.validate('12345', 'IN').isValid, isFalse);
      expect(PhoneUtils.validate('98765abc10', 'IN').isValid, isFalse);
      expect(PhoneUtils.validate('0123456789', 'IN').isValid, isFalse);
      expect(PhoneUtils.validate('98765432101234', 'IN').isValid, isFalse);
      expect(PhoneUtils.validate('9876543210', 'ZZ').isValid, isFalse);
    });
  });

  group('typing numbers', () {
    String clean(String s, [String iso = 'IN']) =>
        PhoneUtils.cleanNational(s, iso);

    test('digits only, capped at the country maximum', () {
      expect(PhoneUtils.maxNationalLength('IN'), 10);
      expect(PhoneUtils.maxNationalLength('US'), 10);
      expect(clean('98765-43210'), '9876543210');
      expect(clean('98765 432109999'), '9876543210');
      expect(clean('abc98765'), '98765');
    });

    test('a re-entered country code is dropped', () {
      expect(clean('+91 98765 43210'), '9876543210');
      expect(clean('0091 98765 43210'), '9876543210');
      expect(clean('919876543210'), '9876543210');
      expect(clean('+1 (202) 555-0123', 'US'), '2025550123');
      expect(clean('12025550123', 'US'), '2025550123');
      // Typing 91 then the number: kept until complete, then dropped.
      expect(clean('91987654321'), '91987654321');
      expect(clean('919876543210'), '9876543210');
      // A real number that starts with 91 is left alone.
      expect(clean('9198765432'), '9198765432');
    });

    test('the trunk prefix is dropped', () {
      expect(clean('09876543210'), '9876543210');
      expect(clean('07911 123456', 'GB'), '7911123456');
    });

    test('the formatter applies the same rules', () {
      final f = PhoneInputFormatter('IN');
      final out = f.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '+91 98765 43210'),
      );
      expect(out.text, '9876543210');
      expect(out.selection.baseOffset, 10);
    });
  });

  group('formatting', () {
    test('national and international formats', () {
      expect(
        PhoneUtils.formatInternational('+919876543210'),
        '+91 98765 43210',
      );
      expect(PhoneUtils.formatInternational('+12025550123'), '+1 202-555-0123');
      expect(PhoneUtils.formatNational('+12025550123'), '(202) 555-0123');
      expect(PhoneUtils.formatNational('+447400123456'), '07400 123456');
    });

    test('masking keeps country code and last four digits', () {
      expect(PhoneUtils.mask('+919876543210'), '+91 ••••••3210');
      expect(PhoneUtils.mask('+12025550123'), '+1 ••••••0123');
    });

    test('nsn and dial URI', () {
      expect(PhoneUtils.nsn('+919876543210'), '9876543210');
      expect(
        PhoneUtils.dialUri('+919876543210').toString(),
        'tel:+919876543210',
      );
    });

    test('unparseable stored values fall back gracefully', () {
      expect(PhoneUtils.formatInternational('garbage'), 'garbage');
      expect(PhoneUtils.mask('garbage'), 'garbage');
    });
  });

  group('country catalogue', () {
    test('India first, calling codes from metadata', () {
      expect(CountryCatalogue.all.first.iso, 'IN');
      expect(CountryCatalogue.india.callingCode, '91');
      expect(CountryCatalogue.byIso('us')!.callingCode, '1');
      expect(CountryCatalogue.byIso('GB')!.callingCode, '44');
      expect(CountryCatalogue.all.length, greaterThan(180));
    });

    test('flags and search', () {
      expect(Country.flagEmoji('IN'), '🇮🇳');
      expect(
        CountryCatalogue.search('ind').map((c) => c.iso),
        containsAll(['IN', 'ID']),
      );
      expect(CountryCatalogue.search('44').map((c) => c.iso), contains('GB'));
    });
  });
}
