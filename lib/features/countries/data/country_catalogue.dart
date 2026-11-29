import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// A country the user can pick for a SIM. Calling codes are read from the
/// libphonenumber metadata bundled in `phone_numbers_parser`, so they stay in
/// sync with the number validator instead of being duplicated by hand.
class Country {
  const Country(this.iso, this.name, this.currency);

  final String iso;
  final String name;
  final String currency;

  IsoCode get isoCode => IsoCode.fromJson(iso);

  String get callingCode => PhoneNumber(isoCode: isoCode, nsn: '').countryCode;

  /// Regional-indicator emoji flag, rendered by the OS emoji font. Needs no
  /// bundled image assets and works offline on Android and iOS.
  String get flag => flagEmoji(iso);

  static String flagEmoji(String iso) {
    if (iso.length != 2) return '🏳️';
    final upper = iso.toUpperCase();
    return String.fromCharCodes(
      upper.codeUnits.map((unit) => 0x1F1E6 + unit - 0x41),
    );
  }
}

/// Bundled, offline country list. India is first because it is the primary
/// market; the rest are alphabetical.
class CountryCatalogue {
  CountryCatalogue._();

  static const defaultIso = 'IN';

  static final List<Country> all = _build();

  static final Map<String, Country> _byIso = {for (final c in all) c.iso: c};

  static Country? byIso(String? iso) =>
      iso == null ? null : _byIso[iso.toUpperCase()];

  static Country get india => _byIso['IN']!;

  static List<Country> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    final digits = q.replaceAll(RegExp(r'[^0-9]'), '');
    return all.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.iso.toLowerCase() == q ||
          (digits.isNotEmpty && c.callingCode.startsWith(digits));
    }).toList();
  }

  static List<Country> _build() {
    final list = <Country>[];
    for (final line in _raw.trim().split('\n')) {
      final parts = line.split('|');
      final iso = parts[0].trim();
      // Skip anything the phone metadata does not know about.
      if (!IsoCode.values.any((c) => c.name == iso)) continue;
      list.add(Country(iso, parts[1].trim(), parts[2].trim()));
    }
    list.sort((a, b) {
      if (a.iso == defaultIso) return -1;
      if (b.iso == defaultIso) return 1;
      return a.name.compareTo(b.name);
    });
    return List.unmodifiable(list);
  }
}

const _raw = '''
AF|Afghanistan|AFN
AL|Albania|ALL
DZ|Algeria|DZD
AD|Andorra|EUR
AO|Angola|AOA
AG|Antigua and Barbuda|XCD
AR|Argentina|ARS
AM|Armenia|AMD
AU|Australia|AUD
AT|Austria|EUR
AZ|Azerbaijan|AZN
BS|Bahamas|BSD
BH|Bahrain|BHD
BD|Bangladesh|BDT
BB|Barbados|BBD
BY|Belarus|BYN
BE|Belgium|EUR
BZ|Belize|BZD
BJ|Benin|XOF
BT|Bhutan|BTN
BO|Bolivia|BOB
BA|Bosnia and Herzegovina|BAM
BW|Botswana|BWP
BR|Brazil|BRL
BN|Brunei|BND
BG|Bulgaria|BGN
BF|Burkina Faso|XOF
BI|Burundi|BIF
KH|Cambodia|KHR
CM|Cameroon|XAF
CA|Canada|CAD
CV|Cape Verde|CVE
CF|Central African Republic|XAF
TD|Chad|XAF
CL|Chile|CLP
CN|China|CNY
CO|Colombia|COP
KM|Comoros|KMF
CG|Congo|XAF
CD|Congo (DRC)|CDF
CR|Costa Rica|CRC
CI|Côte d'Ivoire|XOF
HR|Croatia|EUR
CU|Cuba|CUP
CY|Cyprus|EUR
CZ|Czechia|CZK
DK|Denmark|DKK
DJ|Djibouti|DJF
DM|Dominica|XCD
DO|Dominican Republic|DOP
EC|Ecuador|USD
EG|Egypt|EGP
SV|El Salvador|USD
GQ|Equatorial Guinea|XAF
ER|Eritrea|ERN
EE|Estonia|EUR
SZ|Eswatini|SZL
ET|Ethiopia|ETB
FJ|Fiji|FJD
FI|Finland|EUR
FR|France|EUR
GA|Gabon|XAF
GM|Gambia|GMD
GE|Georgia|GEL
DE|Germany|EUR
GH|Ghana|GHS
GR|Greece|EUR
GD|Grenada|XCD
GT|Guatemala|GTQ
GN|Guinea|GNF
GW|Guinea-Bissau|XOF
GY|Guyana|GYD
HT|Haiti|HTG
HN|Honduras|HNL
HK|Hong Kong|HKD
HU|Hungary|HUF
IS|Iceland|ISK
IN|India|INR
ID|Indonesia|IDR
IR|Iran|IRR
IQ|Iraq|IQD
IE|Ireland|EUR
IL|Israel|ILS
IT|Italy|EUR
JM|Jamaica|JMD
JP|Japan|JPY
JO|Jordan|JOD
KZ|Kazakhstan|KZT
KE|Kenya|KES
KI|Kiribati|AUD
KW|Kuwait|KWD
KG|Kyrgyzstan|KGS
LA|Laos|LAK
LV|Latvia|EUR
LB|Lebanon|LBP
LS|Lesotho|LSL
LR|Liberia|LRD
LY|Libya|LYD
LI|Liechtenstein|CHF
LT|Lithuania|EUR
LU|Luxembourg|EUR
MO|Macao|MOP
MG|Madagascar|MGA
MW|Malawi|MWK
MY|Malaysia|MYR
MV|Maldives|MVR
ML|Mali|XOF
MT|Malta|EUR
MH|Marshall Islands|USD
MR|Mauritania|MRU
MU|Mauritius|MUR
MX|Mexico|MXN
FM|Micronesia|USD
MD|Moldova|MDL
MC|Monaco|EUR
MN|Mongolia|MNT
ME|Montenegro|EUR
MA|Morocco|MAD
MZ|Mozambique|MZN
MM|Myanmar|MMK
NA|Namibia|NAD
NR|Nauru|AUD
NP|Nepal|NPR
NL|Netherlands|EUR
NZ|New Zealand|NZD
NI|Nicaragua|NIO
NE|Niger|XOF
NG|Nigeria|NGN
KP|North Korea|KPW
MK|North Macedonia|MKD
NO|Norway|NOK
OM|Oman|OMR
PK|Pakistan|PKR
PW|Palau|USD
PS|Palestine|ILS
PA|Panama|PAB
PG|Papua New Guinea|PGK
PY|Paraguay|PYG
PE|Peru|PEN
PH|Philippines|PHP
PL|Poland|PLN
PT|Portugal|EUR
PR|Puerto Rico|USD
QA|Qatar|QAR
RO|Romania|RON
RU|Russia|RUB
RW|Rwanda|RWF
KN|Saint Kitts and Nevis|XCD
LC|Saint Lucia|XCD
VC|Saint Vincent and the Grenadines|XCD
WS|Samoa|WST
SM|San Marino|EUR
ST|São Tomé and Príncipe|STN
SA|Saudi Arabia|SAR
SN|Senegal|XOF
RS|Serbia|RSD
SC|Seychelles|SCR
SL|Sierra Leone|SLE
SG|Singapore|SGD
SK|Slovakia|EUR
SI|Slovenia|EUR
SB|Solomon Islands|SBD
SO|Somalia|SOS
ZA|South Africa|ZAR
KR|South Korea|KRW
SS|South Sudan|SSP
ES|Spain|EUR
LK|Sri Lanka|LKR
SD|Sudan|SDG
SR|Suriname|SRD
SE|Sweden|SEK
CH|Switzerland|CHF
SY|Syria|SYP
TW|Taiwan|TWD
TJ|Tajikistan|TJS
TZ|Tanzania|TZS
TH|Thailand|THB
TL|Timor-Leste|USD
TG|Togo|XOF
TO|Tonga|TOP
TT|Trinidad and Tobago|TTD
TN|Tunisia|TND
TR|Türkiye|TRY
TM|Turkmenistan|TMT
TV|Tuvalu|AUD
UG|Uganda|UGX
UA|Ukraine|UAH
AE|United Arab Emirates|AED
GB|United Kingdom|GBP
US|United States|USD
UY|Uruguay|UYU
UZ|Uzbekistan|UZS
VU|Vanuatu|VUV
VA|Vatican City|EUR
VE|Venezuela|VES
VN|Vietnam|VND
YE|Yemen|YER
ZM|Zambia|ZMW
ZW|Zimbabwe|ZWL
''';
