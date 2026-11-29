import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
// The per-country length and prefix tables aren't exported; they are the
// same libphonenumber metadata the parser itself validates against.
// ignore: implementation_imports
import 'package:phone_numbers_parser/src/metadata/metadata_finder.dart';

/// Outcome of validating user input for a SIM number.
class PhoneValidation {
  const PhoneValidation._({this.number, this.error, this.isMobile = false});

  final PhoneNumber? number;
  final String? error;

  /// False for numbers that are valid but not mobile (e.g. landlines),
  /// which we accept with a warning because some data SIMs and
  /// fixed-wireless plans use non-mobile ranges.
  final bool isMobile;

  bool get isValid => number != null && error == null;
  String? get e164 => number?.international;
}

/// Phone-number helpers built on libphonenumber metadata.
///
/// Note: the operator is never inferred from the number. Mobile number
/// portability means a prefix says nothing reliable about the current carrier.
class PhoneUtils {
  PhoneUtils._();

  static PhoneValidation validate(String input, String countryIso) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const PhoneValidation._(error: 'Enter a phone number');
    }
    if (RegExp(r'[A-Za-z]').hasMatch(trimmed)) {
      return const PhoneValidation._(error: 'Use digits only');
    }
    final IsoCode iso;
    try {
      iso = IsoCode.fromJson(countryIso.toUpperCase());
    } on PhoneNumberException {
      return const PhoneValidation._(error: 'Unknown country');
    }
    PhoneNumber parsed;
    try {
      parsed = trimmed.startsWith('+') || trimmed.startsWith('00')
          ? PhoneNumber.parse(trimmed, callerCountry: iso)
          : PhoneNumber.parse(trimmed, destinationCountry: iso);
    } on PhoneNumberException {
      return const PhoneValidation._(error: 'Not a valid phone number');
    }
    if (!parsed.isValid()) {
      return const PhoneValidation._(
        error: 'This number is not valid for the selected country',
      );
    }
    return PhoneValidation._(
      number: parsed,
      isMobile: parsed.isValid(type: PhoneNumberType.mobile),
    );
  }

  static PhoneNumber? tryParseE164(String e164) {
    try {
      return PhoneNumber.parse(e164);
    } on PhoneNumberException {
      return null;
    }
  }

  /// National format, e.g. `098765 43210` for India or `(202) 555-0119`.
  static String formatNational(String e164) =>
      tryParseE164(e164)?.format(format: PhoneNumberFormat.national) ?? e164;

  /// International format, e.g. `+91 98765 43210`.
  static String formatInternational(String e164) =>
      tryParseE164(e164)?.format(format: PhoneNumberFormat.international) ??
      e164;

  /// The number without country code or trunk prefix (national significant
  /// number), used to match SMS references such as "XXXXXX3210".
  static String nsn(String e164) => tryParseE164(e164)?.nsn ?? e164;

  /// `+91 ••••• •3210`: keeps the country code and last four digits, so a
  /// notification on the lock screen doesn't reveal the whole number.
  static String mask(String e164) {
    final parsed = tryParseE164(e164);
    if (parsed == null) return e164;
    final nsn = parsed.nsn;
    if (nsn.length <= 4) return '+${parsed.countryCode} $nsn';
    final hidden = '•' * (nsn.length - 4);
    return '+${parsed.countryCode} $hidden${nsn.substring(nsn.length - 4)}';
  }

  /// Longest national number (without country code) a [countryIso] number
  /// can have. [anyType] also allows special ranges (e.g. 13-digit M2M data
  /// SIMs); otherwise mobile and fixed-line lengths are used.
  static int maxNationalLength(String countryIso, {bool anyType = false}) {
    try {
      final iso = IsoCode.fromJson(countryIso.toUpperCase());
      final l = MetadataFinder.findMetadataLengthForIsoCode(iso);
      final lengths = [
        ...l.mobile,
        ...l.fixedLine,
        if (anyType || (l.mobile.isEmpty && l.fixedLine.isEmpty)) ...l.general,
      ];
      return lengths.isEmpty ? 15 : lengths.reduce(math.max);
    } catch (_) {
      return 15;
    }
  }

  /// Calling code (e.g. `91`) and trunk prefix (e.g. `0`) for a country.
  static ({String callingCode, String? trunkPrefix}) prefixesOf(
    String countryIso,
  ) {
    try {
      final m = MetadataFinder.findMetadataForIsoCode(
        IsoCode.fromJson(countryIso.toUpperCase()),
      );
      return (callingCode: m.countryCode, trunkPrefix: m.nationalPrefix);
    } catch (_) {
      return (callingCode: '', trunkPrefix: null);
    }
  }

  /// Cleans what was typed or pasted into a national number for
  /// [countryIso]: digits only, without a repeated country code
  /// (`+91…`, `0091…`, or `91…` when it would be too long otherwise), without
  /// the trunk prefix (`0…`), and no longer than the country allows.
  static String cleanNational(
    String input,
    String countryIso, {
    bool anyType = false,
  }) {
    final max = maxNationalLength(countryIso, anyType: anyType);
    final (:callingCode, :trunkPrefix) = prefixesOf(countryIso);
    final raw = input.trim();
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    final international = raw.startsWith('+') || raw.startsWith('00');
    if (raw.startsWith('00')) digits = digits.substring(2);
    final cc = callingCode;
    var pendingCode = false;
    if (cc.isNotEmpty && digits.startsWith(cc)) {
      final rest = digits.substring(cc.length);
      if (international || digits.length > max && rest.length >= max) {
        digits = rest;
      } else if (digits.length > max) {
        // Still typing "91" + the number: keep it until it is complete.
        pendingCode = true;
      }
    }
    final tp = trunkPrefix;
    if (!pendingCode &&
        tp != null &&
        tp.isNotEmpty &&
        digits.startsWith(tp) &&
        digits.length > max) {
      digits = digits.substring(tp.length);
    }
    final limit = pendingCode ? cc.length + max : max;
    return digits.length > limit ? digits.substring(0, limit) : digits;
  }

  /// `tel:` URI for the dialer.
  static Uri dialUri(String e164) => Uri(scheme: 'tel', path: e164);
}

/// Input formatter for phone fields: see [PhoneUtils.cleanNational].
class PhoneInputFormatter extends TextInputFormatter {
  PhoneInputFormatter(this.countryIso, {this.anyType = false});

  final String countryIso;
  final bool anyType;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned = PhoneUtils.cleanNational(
      newValue.text,
      countryIso,
      anyType: anyType,
    );
    if (cleaned == newValue.text) return newValue;
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
  }
}
