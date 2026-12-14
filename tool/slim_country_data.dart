// Shrinks a full countries+states dump down to the fields this package reads.
//
// The source format is the `countries+states.json` file from
// https://github.com/dr5hn/countries-states-cities-database.
//
// Usage (from the package root):
//   dart run tool/slim_country_data.dart path/to/countries+states.json
//
// The result is written to lib/utils/country-state.json. Keep the field list
// in sync with Country.fromJson / State.fromJson.
import 'dart:convert';
import 'dart:io';

const _countryFields = [
  'name',
  'iso2',
  'iso3',
  'phone_code',
  'currency_name',
  'currency_symbol',
  'tld',
  'region',
  'emoji',
  'emojiU',
];

const _stateFields = ['name', 'state_code'];

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('usage: dart run tool/slim_country_data.dart <input.json>');
    exit(64);
  }
  final input = jsonDecode(File(args.single).readAsStringSync()) as List;

  final slim = [
    for (final c in input.cast<Map<String, dynamic>>())
      {
        for (final f in _countryFields) f: c[f] ?? '',
        'states': [
          for (final s in (c['states'] as List).cast<Map<String, dynamic>>())
            {for (final f in _stateFields) f: s[f] ?? ''},
        ],
      },
  ];

  final out = File('lib/utils/country-state.json');
  out.writeAsStringSync(jsonEncode(slim));
  stdout.writeln(
    'Wrote ${slim.length} countries '
    '(${out.lengthSync()} bytes) to ${out.path}',
  );
}
