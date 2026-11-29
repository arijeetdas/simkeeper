import '../../../shared/models/enums.dart';

const _mobile = {ConnectionKind.mobileSim, ConnectionKind.dataConnection};
const _all = {
  ConnectionKind.mobileSim,
  ConnectionKind.dataConnection,
  ConnectionKind.broadband,
  ConnectionKind.fixedWireless,
};
const _wired = {ConnectionKind.broadband, ConnectionKind.fixedWireless};
const _mobileAndWired = _all;
const _mobileAndFwa = {
  ConnectionKind.mobileSim,
  ConnectionKind.dataConnection,
  ConnectionKind.fixedWireless,
};

/// Bundled provider definition. Logos are original monogram badges under
/// `assets/icons/operators/`; a provider without one falls back to a
/// generic SIM / broadband icon. Nothing is ever fetched at runtime.
class ProviderSeed {
  const ProviderSeed(
    this.id,
    this.name,
    this.countryIso, {
    this.brandColor,
    this.hasLogo = false,
    this.kinds = _mobile,
  });

  final String id;
  final String name;
  final String countryIso;
  final int? brandColor;
  final bool hasLogo;
  final Set<ConnectionKind> kinds;

  String get kindsCsv => kinds.map((k) => k.name).join(',');

  String? get logoAsset => hasLogo ? 'assets/icons/operators/$id.svg' : null;
}

/// Extensible: add rows here (and an SVG named `<id>.svg` for a badge) and
/// they are seeded on next launch. Users can also add their own providers.
///
/// Brand colours are approximate and only tint the badge.
class ProviderCatalogue {
  ProviderCatalogue._();

  static const List<ProviderSeed> all = [
    // India (primary market)
    ProviderSeed(
      'in_jio',
      'Jio',
      'IN',
      brandColor: 0xFF0F3CC9,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'in_airtel',
      'Airtel',
      'IN',
      brandColor: 0xFFE40000,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('in_vi', 'Vi', 'IN', brandColor: 0xFFEE2A24, hasLogo: true),
    ProviderSeed(
      'in_bsnl',
      'BSNL',
      'IN',
      brandColor: 0xFF1B75BC,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'in_mtnl',
      'MTNL',
      'IN',
      brandColor: 0xFF00539B,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),

    // United States
    ProviderSeed(
      'us_tmobile',
      'T-Mobile',
      'US',
      brandColor: 0xFFE20074,
      hasLogo: true,
      kinds: _mobileAndFwa,
    ),
    ProviderSeed(
      'us_verizon',
      'Verizon',
      'US',
      brandColor: 0xFFCD040B,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'us_att',
      'AT&T',
      'US',
      brandColor: 0xFF009FDB,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('us_uscellular', 'UScellular', 'US', brandColor: 0xFF1D3F94),
    ProviderSeed('us_mint', 'Mint Mobile', 'US', brandColor: 0xFF5ABF8C),
    ProviderSeed(
      'us_cricket',
      'Cricket Wireless',
      'US',
      brandColor: 0xFF00A94F,
    ),

    // United Kingdom
    ProviderSeed(
      'gb_vodafone',
      'Vodafone',
      'GB',
      brandColor: 0xFFE60000,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'gb_o2',
      'O2',
      'GB',
      brandColor: 0xFF0019A5,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'gb_ee',
      'EE',
      'GB',
      brandColor: 0xFF007B85,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'gb_three',
      'Three',
      'GB',
      brandColor: 0xFF2B2B2B,
      hasLogo: true,
      kinds: _mobileAndFwa,
    ),
    ProviderSeed('gb_giffgaff', 'giffgaff', 'GB', brandColor: 0xFF1F1F1F),
    ProviderSeed('gb_tesco', 'Tesco Mobile', 'GB', brandColor: 0xFF00539F),

    // Canada
    ProviderSeed(
      'ca_rogers',
      'Rogers',
      'CA',
      brandColor: 0xFFDA291C,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'ca_bell',
      'Bell',
      'CA',
      brandColor: 0xFF00549A,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'ca_telus',
      'Telus',
      'CA',
      brandColor: 0xFF4B286D,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('ca_freedom', 'Freedom Mobile', 'CA', brandColor: 0xFFF26F21),

    // Australia / New Zealand
    ProviderSeed(
      'au_telstra',
      'Telstra',
      'AU',
      brandColor: 0xFF0064D2,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'au_optus',
      'Optus',
      'AU',
      brandColor: 0xFF00857C,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('au_vodafone', 'Vodafone AU', 'AU', brandColor: 0xFFE60000),
    ProviderSeed('nz_spark', 'Spark', 'NZ', brandColor: 0xFF5A2D82),
    ProviderSeed('nz_one', 'One NZ', 'NZ', brandColor: 0xFF00A0DC),

    // Europe
    ProviderSeed(
      'fr_orange',
      'Orange',
      'FR',
      brandColor: 0xFFFF7900,
      hasLogo: true,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'fr_sfr',
      'SFR',
      'FR',
      brandColor: 0xFFE2001A,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'fr_bouygues',
      'Bouygues Telecom',
      'FR',
      brandColor: 0xFF00295F,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'fr_free',
      'Free Mobile',
      'FR',
      brandColor: 0xFFCD1E25,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'de_telekom',
      'Telekom',
      'DE',
      brandColor: 0xFFE20074,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'de_vodafone',
      'Vodafone DE',
      'DE',
      brandColor: 0xFFE60000,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('de_o2', 'O2 Germany', 'DE', brandColor: 0xFF0019A5),
    ProviderSeed(
      'es_movistar',
      'Movistar',
      'ES',
      brandColor: 0xFF019DF4,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('es_orange', 'Orange ES', 'ES', brandColor: 0xFFFF7900),
    ProviderSeed('es_vodafone', 'Vodafone ES', 'ES', brandColor: 0xFFE60000),
    ProviderSeed(
      'it_tim',
      'TIM',
      'IT',
      brandColor: 0xFF004691,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('it_vodafone', 'Vodafone IT', 'IT', brandColor: 0xFFE60000),
    ProviderSeed('it_windtre', 'WindTre', 'IT', brandColor: 0xFFFF6600),
    ProviderSeed('it_iliad', 'Iliad', 'IT', brandColor: 0xFFCD1E25),
    ProviderSeed(
      'nl_kpn',
      'KPN',
      'NL',
      brandColor: 0xFF009900,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('nl_vodafone', 'Vodafone NL', 'NL', brandColor: 0xFFE60000),
    ProviderSeed('nl_odido', 'Odido', 'NL', brandColor: 0xFF4E2D84),
    ProviderSeed('ie_vodafone', 'Vodafone IE', 'IE', brandColor: 0xFFE60000),
    ProviderSeed('ie_three', 'Three IE', 'IE', brandColor: 0xFF2B2B2B),
    ProviderSeed(
      'ie_eir',
      'eir',
      'IE',
      brandColor: 0xFF6F2C91,
      kinds: _mobileAndWired,
    ),

    // Middle East
    ProviderSeed(
      'ae_etisalat',
      'e& (Etisalat, kinds: _mobileAndWired)',
      'AE',
      brandColor: 0xFFE00800,
    ),
    ProviderSeed(
      'ae_du',
      'du',
      'AE',
      brandColor: 0xFF00A9CE,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'sa_stc',
      'stc',
      'SA',
      brandColor: 0xFF4F008C,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('sa_mobily', 'Mobily', 'SA', brandColor: 0xFF00A1E0),
    ProviderSeed('sa_zain', 'Zain', 'SA', brandColor: 0xFF00A99D),
    ProviderSeed('qa_ooredoo', 'Ooredoo', 'QA', brandColor: 0xFFED1C24),

    // South Asia
    ProviderSeed(
      'bd_grameenphone',
      'Grameenphone',
      'BD',
      brandColor: 0xFF19AAF8,
    ),
    ProviderSeed('bd_robi', 'Robi', 'BD', brandColor: 0xFFE2231A),
    ProviderSeed('bd_banglalink', 'Banglalink', 'BD', brandColor: 0xFFF58220),
    ProviderSeed('bd_teletalk', 'Teletalk', 'BD', brandColor: 0xFF00A651),
    ProviderSeed('pk_jazz', 'Jazz', 'PK', brandColor: 0xFFED1C24),
    ProviderSeed('pk_zong', 'Zong', 'PK', brandColor: 0xFF8DC63F),
    ProviderSeed('pk_telenor', 'Telenor', 'PK', brandColor: 0xFF00ACE6),
    ProviderSeed('pk_ufone', 'Ufone', 'PK', brandColor: 0xFFF7941D),
    ProviderSeed('np_ncell', 'Ncell', 'NP', brandColor: 0xFF7A2182),
    ProviderSeed('np_ntc', 'Nepal Telecom', 'NP', brandColor: 0xFF0055A5),
    ProviderSeed('lk_dialog', 'Dialog', 'LK', brandColor: 0xFFB5121B),
    ProviderSeed('lk_mobitel', 'SLT-Mobitel', 'LK', brandColor: 0xFF00A0E3),

    // East & South-East Asia
    ProviderSeed(
      'jp_docomo',
      'NTT Docomo',
      'JP',
      brandColor: 0xFFCC0033,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('jp_au', 'au', 'JP', brandColor: 0xFFEB5505),
    ProviderSeed(
      'jp_softbank',
      'SoftBank',
      'JP',
      brandColor: 0xFF1E1E1E,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('jp_rakuten', 'Rakuten Mobile', 'JP', brandColor: 0xFFBF0000),
    ProviderSeed(
      'sg_singtel',
      'Singtel',
      'SG',
      brandColor: 0xFFE60012,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'sg_starhub',
      'StarHub',
      'SG',
      brandColor: 0xFF8DC63F,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('sg_m1', 'M1', 'SG', brandColor: 0xFFF26522),
    ProviderSeed('id_telkomsel', 'Telkomsel', 'ID', brandColor: 0xFFEC1C24),
    ProviderSeed('id_indosat', 'Indosat Ooredoo', 'ID', brandColor: 0xFFFFC20E),
    ProviderSeed('id_xl', 'XL Axiata', 'ID', brandColor: 0xFF0066B3),
    ProviderSeed(
      'my_maxis',
      'Maxis',
      'MY',
      brandColor: 0xFF00A859,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('my_celcomdigi', 'CelcomDigi', 'MY', brandColor: 0xFF0091D5),
    ProviderSeed('my_umobile', 'U Mobile', 'MY', brandColor: 0xFFF58220),
    ProviderSeed(
      'ph_globe',
      'Globe',
      'PH',
      brandColor: 0xFF0056A6,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'ph_smart',
      'Smart',
      'PH',
      brandColor: 0xFF00A859,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'th_ais',
      'AIS',
      'TH',
      brandColor: 0xFF7AB800,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'th_true',
      'True',
      'TH',
      brandColor: 0xFFED1C24,
      kinds: _mobileAndWired,
    ),

    // Africa
    ProviderSeed(
      'za_vodacom',
      'Vodacom',
      'ZA',
      brandColor: 0xFFE60000,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('za_mtn', 'MTN', 'ZA', brandColor: 0xFFFFCB05),
    ProviderSeed('ng_mtn', 'MTN Nigeria', 'NG', brandColor: 0xFFFFCB05),
    ProviderSeed('ng_airtel', 'Airtel Nigeria', 'NG', brandColor: 0xFFE40000),
    ProviderSeed('ng_glo', 'Glo', 'NG', brandColor: 0xFF50B848),
    ProviderSeed(
      'ke_safaricom',
      'Safaricom',
      'KE',
      brandColor: 0xFF43B02A,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('ke_airtel', 'Airtel Kenya', 'KE', brandColor: 0xFFE40000),

    // Latin America
    ProviderSeed(
      'br_vivo',
      'Vivo',
      'BR',
      brandColor: 0xFF660099,
      kinds: _mobileAndWired,
    ),
    ProviderSeed(
      'br_claro',
      'Claro',
      'BR',
      brandColor: 0xFFDA291C,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('br_tim', 'TIM Brasil', 'BR', brandColor: 0xFF004691),
    ProviderSeed(
      'mx_telcel',
      'Telcel',
      'MX',
      brandColor: 0xFF0A2C7A,
      kinds: _mobileAndWired,
    ),
    ProviderSeed('mx_att', 'AT&T México', 'MX', brandColor: 0xFF009FDB),
    ProviderSeed('mx_movistar', 'Movistar MX', 'MX', brandColor: 0xFF019DF4),

    // Broadband-only providers
    ProviderSeed(
      'in_act',
      'ACT Fibernet',
      'IN',
      brandColor: 0xFFE31E24,
      kinds: _wired,
    ),
    ProviderSeed(
      'in_hathway',
      'Hathway',
      'IN',
      brandColor: 0xFF0072BC,
      kinds: _wired,
    ),
    ProviderSeed(
      'in_excitel',
      'Excitel',
      'IN',
      brandColor: 0xFFF7941D,
      kinds: _wired,
    ),
    ProviderSeed(
      'in_tataplay',
      'Tata Play Fiber',
      'IN',
      brandColor: 0xFF5A2D82,
      kinds: _wired,
    ),
    ProviderSeed(
      'in_you',
      'YOU Broadband',
      'IN',
      brandColor: 0xFF00A0DF,
      kinds: _wired,
    ),
    ProviderSeed(
      'in_railwire',
      'RailWire',
      'IN',
      brandColor: 0xFF1F4E9C,
      kinds: _wired,
    ),
    ProviderSeed(
      'in_asianet',
      'Asianet Broadband',
      'IN',
      brandColor: 0xFF00539F,
      kinds: _wired,
    ),
    ProviderSeed(
      'us_xfinity',
      'Xfinity',
      'US',
      brandColor: 0xFF6138F5,
      kinds: _wired,
    ),
    ProviderSeed(
      'us_spectrum',
      'Spectrum',
      'US',
      brandColor: 0xFF0099D8,
      kinds: _wired,
    ),
    ProviderSeed('us_cox', 'Cox', 'US', brandColor: 0xFF00AAE7, kinds: _wired),
    ProviderSeed(
      'us_frontier',
      'Frontier',
      'US',
      brandColor: 0xFFFF0037,
      kinds: _wired,
    ),
    ProviderSeed(
      'us_googlefiber',
      'Google Fiber',
      'US',
      brandColor: 0xFF34A853,
      kinds: _wired,
    ),
    ProviderSeed('gb_bt', 'BT', 'GB', brandColor: 0xFF5514B4, kinds: _wired),
    ProviderSeed(
      'gb_sky',
      'Sky Broadband',
      'GB',
      brandColor: 0xFF0072C9,
      kinds: _wired,
    ),
    ProviderSeed(
      'gb_virgin',
      'Virgin Media',
      'GB',
      brandColor: 0xFFED1A3B,
      kinds: _wired,
    ),
    ProviderSeed(
      'gb_talktalk',
      'TalkTalk',
      'GB',
      brandColor: 0xFF8E1F8F,
      kinds: _wired,
    ),
    ProviderSeed(
      'ca_shaw',
      'Shaw',
      'CA',
      brandColor: 0xFF0082BB,
      kinds: _wired,
    ),
    ProviderSeed('au_tpg', 'TPG', 'AU', brandColor: 0xFF222E6C, kinds: _wired),
    ProviderSeed(
      'au_aussie',
      'Aussie Broadband',
      'AU',
      brandColor: 0xFF00A99D,
      kinds: _wired,
    ),
  ];

  static final Map<String, ProviderSeed> _byId = {for (final o in all) o.id: o};

  static ProviderSeed? byId(String id) => _byId[id];

  /// Parses the comma-separated kinds stored in the database.
  static Set<ConnectionKind> parseKinds(String csv) => {
    for (final name in csv.split(','))
      for (final k in ConnectionKind.values)
        if (k.name == name.trim()) k,
  };
}
