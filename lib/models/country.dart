import 'package:country_state_picker/models/state.dart';

/// Country model used by [CountryStatePicker].
class Country {
  /// Country display name, e.g. "Ghana".
  final String name;

  /// ISO-3166 alpha-2 code, e.g. "GH".
  final String iso2;

  /// ISO-3166 alpha-3 code, e.g. "GHA".
  final String iso3;

  /// International phone code, e.g. "233".
  final String phoneCode;

  /// Currency name, e.g. "Ghanaian cedi".
  final String currencyName;

  /// Currency symbol, e.g. "GH₵".
  final String currencySymbol;

  /// Top-level domain, e.g. ".gh".
  final String tld;

  /// Region name, e.g. "Africa".
  final String region;
  // subRegion,

  /// Country flag emoji.
  final String emoji;

  /// Unicode sequence for the flag emoji.
  final String emojiU;

  /// List of states/regions for this country.
  final List<State> states;

  /// Creates a [Country] instance.
  Country({
    required this.states,
    required this.name,
    required this.iso2,
    required this.iso3,
    required this.phoneCode,
    required this.currencyName,
    required this.currencySymbol,
    required this.tld,
    required this.region,
    required this.emoji,
    required this.emojiU,
  });

  /// Creates a [Country] from JSON.
  ///
  /// Missing or null fields become empty strings rather than throwing, so one
  /// incomplete record cannot stop the whole list from loading.
  factory Country.fromJson(Map<String, dynamic> json) {
    String str(String key) => json[key] as String? ?? '';
    return Country(
      states: [
        for (final st in json['states'] as List? ?? const [])
          State.fromJson(st as Map<String, dynamic>),
      ],
      region: str('region'),
      name: str('name'),
      iso2: str('iso2'),
      iso3: str('iso3'),
      phoneCode: str('phone_code'),
      currencyName: str('currency_name'),
      currencySymbol: str('currency_symbol'),
      tld: str('tld'),
      emoji: str('emoji'),
      emojiU: str('emojiU'),
    );
  }
}
