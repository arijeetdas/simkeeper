/// Day/month order used when a numeric date like 04/05/2026 is ambiguous.
enum DateOrder { dayFirst, monthFirst }

/// Operator-specific hints for the SMS parser. Add a rule to teach the parser
/// a new operator; the generic extractors handle the message body.
class OperatorSmsRule {
  const OperatorSmsRule({
    required this.operatorId,
    required this.pattern,
    this.dateOrder = DateOrder.dayFirst,
    this.countryIso,
  });

  /// Matches an operator id in `OperatorCatalogue`.
  final String operatorId;

  /// Case-insensitive pattern that identifies the operator in a message.
  final RegExp pattern;
  final DateOrder dateOrder;
  final String? countryIso;
}

RegExp _r(String source) => RegExp(source, caseSensitive: false);

/// Ordered: more specific patterns first (e.g. "Airtel Nigeria" vs "Airtel").
final List<OperatorSmsRule> kOperatorSmsRules = [
  OperatorSmsRule(
    operatorId: 'in_jio',
    pattern: _r(r'\bjio\b|myjio'),
    countryIso: 'IN',
  ),
  OperatorSmsRule(
    operatorId: 'in_airtel',
    pattern: _r(r'\bairtel\b(?!\s*(nigeria|kenya))'),
    countryIso: 'IN',
  ),
  OperatorSmsRule(
    operatorId: 'in_vi',
    pattern: _r(r'\bvi\b|vodafone\s*idea|\bvi\s*app\b|\bmyvi\b'),
    countryIso: 'IN',
  ),
  OperatorSmsRule(
    operatorId: 'in_bsnl',
    pattern: _r(r'\bbsnl\b'),
    countryIso: 'IN',
  ),
  OperatorSmsRule(
    operatorId: 'in_mtnl',
    pattern: _r(r'\bmtnl\b'),
    countryIso: 'IN',
  ),
  OperatorSmsRule(
    operatorId: 'us_tmobile',
    pattern: _r(r't-?mobile'),
    dateOrder: DateOrder.monthFirst,
    countryIso: 'US',
  ),
  OperatorSmsRule(
    operatorId: 'us_verizon',
    pattern: _r(r'\bverizon\b'),
    dateOrder: DateOrder.monthFirst,
    countryIso: 'US',
  ),
  OperatorSmsRule(
    operatorId: 'us_att',
    pattern: _r(r'\bat&t\b|\batt\b(?!ach)'),
    dateOrder: DateOrder.monthFirst,
    countryIso: 'US',
  ),
  OperatorSmsRule(
    operatorId: 'us_mint',
    pattern: _r(r'mint\s*mobile'),
    dateOrder: DateOrder.monthFirst,
    countryIso: 'US',
  ),
  OperatorSmsRule(
    operatorId: 'us_cricket',
    pattern: _r(r'\bcricket\s*wireless\b'),
    dateOrder: DateOrder.monthFirst,
    countryIso: 'US',
  ),
  OperatorSmsRule(
    operatorId: 'ca_rogers',
    pattern: _r(r'\brogers\b'),
    countryIso: 'CA',
  ),
  OperatorSmsRule(
    operatorId: 'ca_bell',
    pattern: _r(r'\bbell\s*(mobility|canada)?\b'),
    countryIso: 'CA',
  ),
  OperatorSmsRule(
    operatorId: 'gb_ee',
    pattern: _r(r'\bEE\b'),
    countryIso: 'GB',
  ),
  OperatorSmsRule(
    operatorId: 'gb_o2',
    pattern: _r(r'\bo2\b'),
    countryIso: 'GB',
  ),
  OperatorSmsRule(
    operatorId: 'gb_three',
    pattern: _r(r'\bthree\b|\b3\s*uk\b'),
    countryIso: 'GB',
  ),
  OperatorSmsRule(
    operatorId: 'gb_giffgaff',
    pattern: _r(r'giffgaff'),
    countryIso: 'GB',
  ),
  OperatorSmsRule(
    operatorId: 'gb_vodafone',
    pattern: _r(r'\bvodafone\b(?!\s*idea)'),
    countryIso: 'GB',
  ),
  OperatorSmsRule(
    operatorId: 'au_telstra',
    pattern: _r(r'\btelstra\b'),
    countryIso: 'AU',
  ),
  OperatorSmsRule(
    operatorId: 'au_optus',
    pattern: _r(r'\boptus\b'),
    countryIso: 'AU',
  ),
  OperatorSmsRule(
    operatorId: 'fr_orange',
    pattern: _r(r'\borange\b'),
    countryIso: 'FR',
  ),
  OperatorSmsRule(
    operatorId: 'bd_grameenphone',
    pattern: _r(r'grameenphone|\bGP\b'),
    countryIso: 'BD',
  ),
  OperatorSmsRule(
    operatorId: 'bd_robi',
    pattern: _r(r'\brobi\b'),
    countryIso: 'BD',
  ),
  OperatorSmsRule(
    operatorId: 'bd_banglalink',
    pattern: _r(r'banglalink'),
    countryIso: 'BD',
  ),
  OperatorSmsRule(
    operatorId: 'pk_jazz',
    pattern: _r(r'\bjazz\b'),
    countryIso: 'PK',
  ),
  OperatorSmsRule(
    operatorId: 'pk_zong',
    pattern: _r(r'\bzong\b'),
    countryIso: 'PK',
  ),
  OperatorSmsRule(
    operatorId: 'pk_ufone',
    pattern: _r(r'\bufone\b'),
    countryIso: 'PK',
  ),
  OperatorSmsRule(
    operatorId: 'np_ncell',
    pattern: _r(r'\bncell\b'),
    countryIso: 'NP',
  ),
  OperatorSmsRule(
    operatorId: 'lk_dialog',
    pattern: _r(r'\bdialog\b'),
    countryIso: 'LK',
  ),
  OperatorSmsRule(
    operatorId: 'ae_du',
    pattern: _r(r'\bdu\b'),
    countryIso: 'AE',
  ),
  OperatorSmsRule(
    operatorId: 'ae_etisalat',
    pattern: _r(r'etisalat|\be&'),
    countryIso: 'AE',
  ),
  OperatorSmsRule(
    operatorId: 'ke_safaricom',
    pattern: _r(r'safaricom|m-?pesa'),
    countryIso: 'KE',
  ),
  OperatorSmsRule(
    operatorId: 'ng_glo',
    pattern: _r(r'\bglo\b'),
    countryIso: 'NG',
  ),
  OperatorSmsRule(
    operatorId: 'za_vodacom',
    pattern: _r(r'vodacom'),
    countryIso: 'ZA',
  ),
  OperatorSmsRule(
    operatorId: 'ph_globe',
    pattern: _r(r'\bglobe\b'),
    dateOrder: DateOrder.monthFirst,
    countryIso: 'PH',
  ),
  OperatorSmsRule(
    operatorId: 'my_maxis',
    pattern: _r(r'\bmaxis\b|hotlink'),
    countryIso: 'MY',
  ),
  OperatorSmsRule(
    operatorId: 'sg_singtel',
    pattern: _r(r'singtel'),
    countryIso: 'SG',
  ),
];
