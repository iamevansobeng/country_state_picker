import 'package:country_state_picker/components/search_sheet.dart';
import 'package:country_state_picker/country_state_picker.dart';
import 'package:country_state_picker/models/country.dart';
import 'package:country_state_picker/utils/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] inside a Form and waits for the asset to load.
Future<GlobalKey<FormState>> pumpPicker(WidgetTester t, Widget child) async {
  final formKey = GlobalKey<FormState>();
  await t.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Form(key: formKey, child: child),
      ),
    ),
  );
  await settleLoad(t);
  return formKey;
}

/// Asset loading is real async work, which fake-async test time won't run.
Future<void> settleLoad(WidgetTester t) async {
  await t.runAsync(() => loadCountries());
  await t.pumpAndSettle();
}

void main() {
  group('data', () {
    test('loads every country with the fields the models expose', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final countries = await loadCountries();
      expect(countries, hasLength(250));
      final gh = countries.firstWhere((c) => c.iso2 == 'GH');
      expect(gh.name, 'Ghana');
      expect(gh.iso3, 'GHA');
      expect(gh.phoneCode, '233');
      expect(gh.emoji, '🇬🇭');
      expect(gh.states.map((s) => s.name), contains('Ashanti'));
    });

    test('concurrent callers share one load', () {
      TestWidgetsFlutterBinding.ensureInitialized();
      resetCountryCache();
      expect(identical(loadCountries(), loadCountries()), isTrue);
    });

    test('Country.fromJson tolerates missing fields', () {
      final c = Country.fromJson({'name': 'Nowhere'});
      expect(c.name, 'Nowhere');
      expect(c.iso2, '');
      expect(c.states, isEmpty);
    });
  });

  group('validation', () {
    testWidgets('a pre-selected country passes a "required" validator', (
      t,
    ) async {
      final form = await pumpPicker(
        t,
        CountryStatePicker(
          initialCountry: 'GH',
          initialState: 'Ashanti',
          onCountryChanged: (_) {},
          onStateChanged: (_) {},
          countryValidator: (v) => v == null ? 'country required' : null,
          stateValidator: (v) => v == null ? 'state required' : null,
        ),
      );
      expect(form.currentState!.validate(), isTrue);
    });

    testWidgets('validators receive names and can fail', (t) async {
      String? seen;
      final form = await pumpPicker(
        t,
        CountryStatePicker(
          initialCountry: 'GH',
          showStateField: false,
          onCountryChanged: (_) {},
          onStateChanged: (_) {},
          countryValidator: (v) {
            seen = v;
            return 'nope';
          },
        ),
      );
      expect(form.currentState!.validate(), isFalse);
      expect(seen, 'Ghana');
      await t.pump();
      expect(find.text('nope'), findsOneWidget);
    });

    testWidgets('an empty picker fails a "required" validator', (t) async {
      final form = await pumpPicker(
        t,
        CountryStatePicker(
          onCountryChanged: (_) {},
          onStateChanged: (_) {},
          countryValidator: (v) => v == null ? 'country required' : null,
        ),
      );
      expect(form.currentState!.validate(), isFalse);
    });

    testWidgets('Form.reset() does not throw', (t) async {
      final form = await pumpPicker(
        t,
        CountryStatePicker(onCountryChanged: (_) {}, onStateChanged: (_) {}),
      );
      form.currentState!.reset();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  });

  group('selection', () {
    testWidgets('states with duplicate names can be selected', (t) async {
      // Croatia has two states named "Zagreb" (codes 01 and 21).
      String? picked;
      await pumpPicker(
        t,
        CountryStatePicker(
          initialCountry: 'HR',
          initialState: '21',
          onCountryChanged: (_) {},
          onStateChanged: (s) => picked = s,
        ),
      );
      expect(t.takeException(), isNull);
      expect(picked, 'Zagreb');
    });

    testWidgets('picking a country from the dropdown fires the callback', (
      t,
    ) async {
      final changes = <String>[];
      await pumpPicker(
        t,
        CountryStatePicker(
          countryFilter: const ['GH', 'NG'],
          onCountryChanged: changes.add,
          onStateChanged: (_) {},
        ),
      );
      await t.tap(find.text('Choose Country'));
      await t.pumpAndSettle();
      await t.tap(find.text('Nigeria').last);
      await t.pumpAndSettle();
      expect(changes, ['Nigeria']);
    });

    testWidgets('countryFilter is case-insensitive', (t) async {
      await pumpPicker(
        t,
        CountryStatePicker(
          countryFilter: const ['gh', 'nigeria'],
          onCountryChanged: (_) {},
          onStateChanged: (_) {},
        ),
      );
      await t.tap(find.text('Choose Country'));
      await t.pumpAndSettle();
      expect(find.text('Ghana'), findsWidgets);
      expect(find.text('Nigeria'), findsWidgets);
      expect(find.text('Kenya'), findsNothing);
    });

    testWidgets('changing initialCountry later moves the selection', (t) async {
      final changes = <String>[];
      Widget picker(String code) => MaterialApp(
        home: Scaffold(
          body: CountryStatePicker(
            initialCountry: code,
            showStateField: false,
            onCountryChanged: changes.add,
            onStateChanged: (_) {},
          ),
        ),
      );
      await t.pumpWidget(picker('GH'));
      await settleLoad(t);
      await t.pumpWidget(picker('KE'));
      await t.pumpAndSettle();
      expect(changes, ['Ghana', 'Kenya']);
      expect(find.text('Kenya'), findsOneWidget);
    });

    testWidgets('narrowing countryFilter clears a filtered-out selection', (
      t,
    ) async {
      Widget picker(List<String> filter) => MaterialApp(
        home: Scaffold(
          body: CountryStatePicker(
            initialCountry: 'GH',
            countryFilter: filter,
            showStateField: false,
            onCountryChanged: (_) {},
            onStateChanged: (_) {},
          ),
        ),
      );
      await t.pumpWidget(picker(const ['GH', 'NG']));
      await settleLoad(t);
      expect(find.text('Ghana'), findsOneWidget);
      await t.pumpWidget(picker(const ['NG']));
      await t.pumpAndSettle();
      expect(find.text('Ghana'), findsNothing);
      expect(find.text('Choose Country'), findsOneWidget);
    });
  });

  group('searchable', () {
    testWidgets('finds a country by ISO code and a state by name', (t) async {
      String? country;
      String? state;
      final form = await pumpPicker(
        t,
        CountryStatePicker(
          searchable: true,
          onCountryChanged: (c) => country = c,
          onStateChanged: (s) => state = s,
          countryValidator: (v) => v == null ? 'country required' : null,
          stateValidator: (v) => v == null ? 'state required' : null,
        ),
      );
      expect(form.currentState!.validate(), isFalse);
      await t.pump();
      expect(find.text('country required'), findsOneWidget);

      await t.tap(find.text('Choose Country'));
      await t.pumpAndSettle();
      // "DEU" is Germany's ISO3 code; no country name contains it.
      await t.enterText(find.byType(TextField), 'DEU');
      await t.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget);
      await t.enterText(find.byType(TextField), 'gh');
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ListTile, 'Ghana'));
      await t.pumpAndSettle();
      expect(country, 'Ghana');

      await t.tap(find.text('Choose State'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'ashan');
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ListTile, 'Ashanti'));
      await t.pumpAndSettle();
      expect(state, 'Ashanti');

      expect(form.currentState!.validate(), isTrue);
    });

    testWidgets('ignores accents and shows an empty state', (t) async {
      await pumpPicker(
        t,
        CountryStatePicker(
          searchable: true,
          noSearchResultsText: 'Nothing here',
          onCountryChanged: (_) {},
          onStateChanged: (_) {},
        ),
      );
      await t.tap(find.text('Choose Country'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'curacao');
      await t.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Curaçao'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'zzzz');
      await t.pumpAndSettle();
      expect(find.text('Nothing here'), findsOneWidget);
    });

    testWidgets('a disabled picker does not open the sheet', (t) async {
      await pumpPicker(
        t,
        CountryStatePicker(
          searchable: true,
          enabled: false,
          initialCountry: 'GH',
          onCountryChanged: (_) {},
          onStateChanged: (_) {},
        ),
      );
      expect(find.text('Ghana'), findsOneWidget);
      await t.tap(find.text('Ghana'));
      await t.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });
  });

  test('foldForSearch strips accents and case', () {
    expect(foldForSearch('Curaçao'), 'curacao');
    expect(foldForSearch('Åland Islands'), 'aland islands');
    expect(foldForSearch('São Tomé'), 'sao tome');
  });
}
