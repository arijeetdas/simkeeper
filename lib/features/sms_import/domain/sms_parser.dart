import '../../../core/utilities/local_date.dart';
import 'operator_sms_rules.dart';

/// How sure the parser is about a field. Anything below [high] is shown to
/// the user as "please check".
enum Confidence { low, medium, high }

class ParsedField<T> {
  const ParsedField(this.value, this.confidence, {this.note});

  final T value;
  final Confidence confidence;

  /// Why the confidence is reduced, e.g. "Assumed day/month order".
  final String? note;

  bool get needsReview => confidence != Confidence.high;
}

/// A reference to the SIM in the message: a full number, or a masked one
/// such as `98XXXXXX10` (leading 98, trailing 10).
class NumberHint {
  const NumberHint({this.fullDigits, this.leading = '', this.trailing = ''});

  final String? fullDigits;
  final String leading;
  final String trailing;

  /// Whether this hint is consistent with a SIM's national number.
  bool matches(String nationalNumber) {
    final nsn = nationalNumber.replaceAll(RegExp(r'\D'), '');
    if (fullDigits != null) {
      return nsn.endsWith(fullDigits!) || fullDigits!.endsWith(nsn);
    }
    if (trailing.isEmpty) return false;
    return nsn.endsWith(trailing) &&
        (leading.isEmpty || nsn.startsWith(leading));
  }

  @override
  String toString() => fullDigits ?? '$leading…$trailing';
}

class ParsedSms {
  const ParsedSms({
    required this.isLikelyRecharge,
    this.amountMinor,
    this.currency,
    this.rechargeDate,
    this.validityDays,
    this.validityMonths,
    this.expiryDate,
    this.operatorId,
    this.planName,
    this.dataAllowance,
    this.callingBenefits,
    this.smsBenefits,
    this.transactionRef,
    this.numberHints = const [],
    this.warnings = const [],
    this.noExpiry = false,
  });

  final bool isLikelyRecharge;
  final ParsedField<int>? amountMinor;
  final String? currency;
  final ParsedField<LocalDate>? rechargeDate;
  final ParsedField<int>? validityDays;
  final ParsedField<int>? validityMonths;
  final ParsedField<LocalDate>? expiryDate;
  final ParsedField<String>? operatorId;
  final ParsedField<String>? planName;
  final String? dataAllowance;
  final String? callingBenefits;
  final String? smsBenefits;
  final String? transactionRef;
  final List<NumberHint> numberHints;
  final List<String> warnings;

  /// The message says the validity is unlimited / lifetime / no expiry.
  final bool noExpiry;

  bool get hasAnyField =>
      amountMinor != null ||
      rechargeDate != null ||
      validityDays != null ||
      validityMonths != null ||
      expiryDate != null;
}

/// Offline, rule-based recharge SMS parser.
///
/// It never touches the SMS inbox: the user pastes or shares the text. It
/// extracts what it can, marks guesses with a lower [Confidence], and leaves
/// the final decision to the confirmation screen.
class SmsParser {
  SmsParser({List<OperatorSmsRule>? rules})
    : rules = rules ?? kOperatorSmsRules;

  final List<OperatorSmsRule> rules;

  static const _monthNames = {
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  static const _mon =
      r'(?:jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|'
      r'aug(?:ust)?|sept?(?:ember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)';

  /// Any date token we know how to read. Order matters: ISO first.
  static final _dateToken = RegExp(
    r'(\d{4}-\d{1,2}-\d{1,2})'
    r'|(\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{2,4})'
    '|(\\d{1,2}(?:st|nd|rd|th)?[\\s\\-]?$_mon[\\s\\-,]*(?:\\d{4}|\\d{2})?)'
    '|($_mon\\s+\\d{1,2}(?:st|nd|rd|th)?(?:,?\\s*\\d{4})?)',
    caseSensitive: false,
  );

  static final _expiryLead = RegExp(
    r'(valid(?:ity)?\s*(?:is\s*)?(?:till|until|upto|up\s*to|thru|through|'
    r'ends?(?:\s*on)?)|expir(?:y|es|ing|ation)?\s*(?:date|on)?|'
    r'renews?\s*on|due\s*(?:on|date)|next\s*recharge\s*(?:by|on)?|'
    r'end\s*date|valid\s*to)\s*[:\-]?\s*$',
    caseSensitive: false,
  );

  static final _rechargeDateLead = RegExp(
    r'(on|dated|date|recharged\s*on|received\s*on|w\.e\.f\.?|from)\s*[:\-]?\s*$',
    caseSensitive: false,
  );

  ParsedSms parse(String message, {LocalDate? receivedOn}) {
    final today = receivedOn ?? LocalDate.today();
    final text = message.replaceAll(RegExp(r'\s+'), ' ').trim();
    final lower = text.toLowerCase();
    final warnings = <String>[];

    if (text.isEmpty) {
      return const ParsedSms(
        isLikelyRecharge: false,
        warnings: ['The message is empty.'],
      );
    }

    // Operator
    OperatorSmsRule? rule;
    for (final r in rules) {
      if (r.pattern.hasMatch(text)) {
        rule = r;
        break;
      }
    }
    final dateOrder = rule?.dateOrder ?? DateOrder.dayFirst;

    // Amount
    final amount = _parseAmount(text);

    // Dates: classify each token by the words just before it.
    ParsedField<LocalDate>? expiry;
    ParsedField<LocalDate>? rechargeDate;
    final unclassified = <ParsedField<LocalDate>>[];
    for (final m in _dateToken.allMatches(text)) {
      final parsed = _parseDate(m.group(0)!, dateOrder, today);
      if (parsed == null) continue;
      final before = text.substring(m.start > 40 ? m.start - 40 : 0, m.start);
      if (expiry == null && _expiryLead.hasMatch(before)) {
        expiry = parsed;
      } else if (rechargeDate == null && _rechargeDateLead.hasMatch(before)) {
        rechargeDate = parsed;
      } else {
        unclassified.add(parsed);
      }
    }
    // A lone unlabelled date in a "valid ... <date>" message is the expiry;
    // otherwise treat the first unlabelled date as the recharge date.
    for (final d in unclassified) {
      if (rechargeDate == null && expiry != null) {
        rechargeDate = _lower(d, 'Date not labelled; assumed recharge date');
      } else if (expiry == null && rechargeDate != null) {
        expiry = _lower(d, 'Date not labelled; assumed expiry date');
      } else {
        rechargeDate ??= _lower(d, 'Date not labelled; assumed recharge date');
      }
    }

    // Validity
    final noExpiry = RegExp(
      r'(unlimited|lifetime|life\s*time|no)\s*validity|validity\s*[:\-]?\s*'
      r'(unlimited|lifetime|life\s*time|n\.?a\.?)|never\s*expires?|no\s*expiry',
      caseSensitive: false,
    ).hasMatch(text);
    final validityDays = noExpiry ? null : _parseValidityDays(text);
    final validityMonths = (noExpiry || validityDays != null)
        ? null
        : _parseValidityMonths(text);

    if (expiry != null &&
        rechargeDate != null &&
        expiry.value.isBefore(rechargeDate.value)) {
      warnings.add('The expiry date is before the recharge date.');
      expiry = _lower(
        expiry,
        'Earlier than the recharge date',
        to: Confidence.low,
      );
    }

    if (expiry != null && rechargeDate != null && validityDays != null) {
      final span = rechargeDate.value.daysUntil(expiry.value);
      final v = validityDays.value;
      if (span != v && span != v - 1) {
        warnings.add(
          'Validity ($v days) and expiry date don\'t agree. Please check both.',
        );
      }
    }

    final isLikely =
        amount != null &&
        RegExp(
          r'recharg|top.?up|plan|pack|validity|valid\s*(till|for|upto)|'
          r'renew|payment|subscribed|activated|benefit',
          caseSensitive: false,
        ).hasMatch(lower);
    if (!isLikely) {
      warnings.add(
        amount == null
            ? 'No recharge amount found in this message.'
            : 'This doesn\'t look like a recharge confirmation.',
      );
    }

    return ParsedSms(
      isLikelyRecharge: isLikely,
      amountMinor: amount?.$1,
      currency: amount?.$2,
      rechargeDate: rechargeDate,
      validityDays: validityDays,
      validityMonths: validityMonths,
      expiryDate: expiry,
      operatorId: rule == null
          ? null
          : ParsedField(
              rule.operatorId,
              Confidence.medium,
              note: 'Detected from the message text',
            ),
      planName: _parsePlanName(text),
      dataAllowance: _parseData(text),
      callingBenefits: _parseCalls(text),
      smsBenefits: _parseSms(text),
      transactionRef: _parseTxn(text),
      numberHints: _parseNumbers(text),
      warnings: warnings,
      noExpiry: noExpiry,
    );
  }

  ParsedField<LocalDate> _lower(
    ParsedField<LocalDate> f,
    String note, {
    Confidence to = Confidence.medium,
  }) {
    final c = f.confidence.index < to.index ? f.confidence : to;
    return ParsedField(f.value, c, note: f.note ?? note);
  }

  // ---------------------------------------------------------------- amount

  static final _amountPatterns = [
    // Amount right after a recharge keyword: "recharge of Rs. 299"
    RegExp(
      r'(?:recharge|top.?up|payment|amount|mrp|plan|pack|paid|debited)'
      r'[^0-9₹$£€]{0,25}?(rs\.?|inr|₹|\$|usd|£|gbp|€|eur)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    ),
    RegExp(
      r'(rs\.?|inr|₹|\$|usd|£|gbp|€|eur)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    ),
    RegExp(
      r'()([0-9][0-9,]*(?:\.[0-9]{1,2})?)\s*(?:rs|rupees|inr)\b',
      caseSensitive: false,
    ),
  ];

  (ParsedField<int>, String)? _parseAmount(String text) {
    for (var i = 0; i < _amountPatterns.length; i++) {
      final m = _amountPatterns[i].firstMatch(text);
      if (m == null) continue;
      final raw = m.group(2)!.replaceAll(',', '');
      final value = double.tryParse(raw);
      if (value == null || value <= 0 || value > 1000000) continue;
      final symbol = m.group(1)!.toLowerCase();
      final currency = switch (symbol) {
        r'$' || 'usd' => 'USD',
        '£' || 'gbp' => 'GBP',
        '€' || 'eur' => 'EUR',
        _ => 'INR',
      };
      return (
        ParsedField(
          (value * 100).round(),
          i == 0 ? Confidence.high : Confidence.medium,
          note: i == 0 ? null : 'Amount not next to a recharge keyword',
        ),
        currency,
      );
    }
    return null;
  }

  // ----------------------------------------------------------------- dates

  ParsedField<LocalDate>? _parseDate(
    String token,
    DateOrder order,
    LocalDate today,
  ) {
    final t = token.trim().toLowerCase().replaceAll(
      RegExp(r'(st|nd|rd|th)\b'),
      '',
    );

    // ISO yyyy-mm-dd
    var m = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(t);
    if (m != null) {
      return _make(
        int.parse(m[1]!),
        int.parse(m[2]!),
        int.parse(m[3]!),
        Confidence.high,
      );
    }

    // Numeric dd/mm/yyyy or mm/dd/yyyy
    m = RegExp(r'^(\d{1,2})[\/\-.](\d{1,2})[\/\-.](\d{2,4})$').firstMatch(t);
    if (m != null) {
      final a = int.parse(m[1]!);
      final b = int.parse(m[2]!);
      final year = _year(m[3]!);
      if (year == null) return null;
      if (a > 12 && b <= 12) return _make(year, b, a, Confidence.high);
      if (b > 12 && a <= 12) return _make(year, a, b, Confidence.high);
      if (a == b) return _make(year, a, b, Confidence.high);
      final dayFirst = order == DateOrder.dayFirst;
      return _make(
        year,
        dayFirst ? b : a,
        dayFirst ? a : b,
        Confidence.medium,
        note: dayFirst ? 'Read as day/month/year' : 'Read as month/day/year',
      );
    }

    // 25 Dec 2026, 25-Dec-26, 25 December
    m = RegExp('^(\\d{1,2})[\\s\\-]?($_mon)[\\s\\-,]*(\\d{4}|\\d{2})?\$')
        .firstMatch(t);
    if (m != null) {
      return _withMonthName(int.parse(m[1]!), m[2]!, m[3], today);
    }

    // Dec 25, 2026
    m = RegExp('^($_mon)\\s+(\\d{1,2})(?:,?\\s*(\\d{4}))?\$').firstMatch(t);
    if (m != null) {
      return _withMonthName(int.parse(m[2]!), m[1]!, m[3], today);
    }
    return null;
  }

  ParsedField<LocalDate>? _withMonthName(
    int day,
    String monthName,
    String? yearText,
    LocalDate today,
  ) {
    final month = _monthNames[monthName.toLowerCase()];
    if (month == null) return null;
    if (yearText != null && yearText.isNotEmpty) {
      final year = _year(yearText);
      if (year == null) return null;
      return _make(year, month, day, Confidence.high);
    }
    // No year: choose the occurrence closest to when the SMS arrived.
    var year = today.year;
    final candidate = _make(year, month, day, Confidence.medium);
    if (candidate == null) return null;
    if (today.daysUntil(candidate.value) < -180) year += 1;
    if (today.daysUntil(candidate.value) > 180) year -= 1;
    return _make(
      year,
      month,
      day,
      Confidence.medium,
      note: 'Year not in message; assumed $year',
    );
  }

  int? _year(String text) {
    final y = int.tryParse(text);
    if (y == null) return null;
    if (text.length == 2) return 2000 + y;
    if (y < 2000 || y > 2100) return null;
    return y;
  }

  ParsedField<LocalDate>? _make(
    int y,
    int m,
    int d,
    Confidence c, {
    String? note,
  }) {
    if (m < 1 || m > 12 || d < 1 || d > LocalDate.daysInMonth(y, m)) {
      return null;
    }
    return ParsedField(LocalDate(y, m, d), c, note: note);
  }

  // -------------------------------------------------------------- validity

  ParsedField<int>? _parseValidityDays(String text) {
    final labelled = RegExp(
      r'(?:validity|valid\s*for|valid\s*upto|for\s*a\s*period\s*of)\s*'
      r'(?:of\s*)?[:\-]?\s*(\d{1,4})\s*(?:days?|d)\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (labelled != null) {
      return ParsedField(int.parse(labelled[1]!), Confidence.high);
    }
    final trailing = RegExp(
      r'(\d{1,4})\s*days?\s*(?:validity|valid)',
      caseSensitive: false,
    ).firstMatch(text);
    if (trailing != null) {
      return ParsedField(int.parse(trailing[1]!), Confidence.high);
    }
    // "for 56 days" (but not "100 SMS/day" or "1.5GB/day").
    final loose = RegExp(
      r'\bfor\s*(\d{1,4})\s*days?\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (loose != null) {
      return ParsedField(
        int.parse(loose[1]!),
        Confidence.medium,
        note: 'Validity inferred from "for N days"',
      );
    }
    return null;
  }

  ParsedField<int>? _parseValidityMonths(String text) {
    final m = RegExp(
      r'(?:validity|valid\s*for|for)\s*[:\-]?\s*(\d{1,2})\s*months?\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (m == null) return null;
    return ParsedField(int.parse(m[1]!), Confidence.medium);
  }

  // -------------------------------------------------------------- benefits

  String? _parseData(String text) {
    final m = RegExp(
      r'(\d+(?:\.\d+)?)\s*(GB|MB|TB)(\s*(?:/|per)\s*day)?',
      caseSensitive: false,
    ).firstMatch(text);
    if (m != null) {
      return '${m[1]} ${m[2]!.toUpperCase()}${m[3] != null ? '/day' : ''}';
    }
    if (RegExp(
      r'unlimited\s*(5g\s*)?data',
      caseSensitive: false,
    ).hasMatch(text)) {
      return 'Unlimited data';
    }
    return null;
  }

  String? _parseCalls(String text) {
    if (RegExp(
      r'unlimited\s*(?:local\s*(?:&|and|,)?\s*std\s*)?(?:voice|calls?|calling|talk)',
      caseSensitive: false,
    ).hasMatch(text)) {
      return 'Unlimited calls';
    }
    final m = RegExp(
      r'(\d{2,5})\s*(?:mins?|minutes)\b',
      caseSensitive: false,
    ).firstMatch(text);
    return m == null ? null : '${m[1]} minutes';
  }

  String? _parseSms(String text) {
    final m = RegExp(
      r'(\d{1,5})\s*SMS(\s*(?:/|per)\s*day)?',
      caseSensitive: false,
    ).firstMatch(text);
    if (m != null) return '${m[1]} SMS${m[2] != null ? '/day' : ''}';
    if (RegExp(
      r'unlimited\s*(?:sms|texts?)',
      caseSensitive: false,
    ).hasMatch(text)) {
      return 'Unlimited SMS';
    }
    return null;
  }

  ParsedField<String>? _parsePlanName(String text) {
    final m = RegExp(
      r'(?:plan\s*name|pack\s*name|plan|pack)\s*[:\-]\s*([A-Za-z0-9₹][^.;,\n]{1,40})',
      caseSensitive: false,
    ).firstMatch(text);
    if (m == null) return null;
    final name = m[1]!.trim();
    // "Plan: 2GB/day" is a benefit list, not a name.
    if (RegExp(
      r'^\d+(\.\d+)?\s*(gb|mb)',
      caseSensitive: false,
    ).hasMatch(name)) {
      return null;
    }
    return ParsedField(name, Confidence.medium);
  }

  String? _parseTxn(String text) {
    final m = RegExp(
      r'(?:txn|transaction|trans|order|ref(?:erence)?)\s*(?:id|no\.?|number|#)?'
      r'\s*[:\-#]?\s*([A-Za-z0-9]{6,30})',
      caseSensitive: false,
    ).firstMatch(text);
    if (m == null) return null;
    final ref = m[1]!;
    return RegExp(r'\d').hasMatch(ref) ? ref : null;
  }

  // --------------------------------------------------------------- numbers

  List<NumberHint> _parseNumbers(String text) {
    final hints = <NumberHint>[];
    for (final m in RegExp(r'(\d{0,4})[xX*•]{3,}(\d{2,4})').allMatches(text)) {
      hints.add(NumberHint(leading: m[1] ?? '', trailing: m[2]!));
    }
    for (final m in RegExp(
      r'(?<![\d.])(?:\+?\d{1,3}[\s-]?)?(\d{10})(?![\d.])',
    ).allMatches(text)) {
      final digits = m[1]!;
      // Skip transaction references that happen to be 10 digits long.
      final before = text.substring(m.start > 15 ? m.start - 15 : 0, m.start);
      if (RegExp(
        r'(txn|transaction|order|ref|id)\W*$',
        caseSensitive: false,
      ).hasMatch(before)) {
        continue;
      }
      hints.add(NumberHint(fullDigits: digits));
    }
    return hints;
  }
}
