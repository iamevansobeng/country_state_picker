## 0.2.1

No code changes.

- Releases are now published to pub.dev automatically from GitHub Actions
- README: new "Releasing" section

## 0.2.0

No breaking changes: every existing parameter and callback works as before.
Requires Flutter 3.35 or newer (0.1.2 already did; its pubspec just didn't say so).

- NEW: `searchable` — tap a field to open a bottom sheet with a search box.
  Countries match by name, ISO2 or ISO3 code; states by name or state code.
  Accents are ignored ("curacao" finds "Curaçao").
- NEW: `searchHintText` and `noSearchResultsText` to customise the search sheet
- FIX: validators can now return `null` to pass. `ValidatorFunction` was typed
  `String Function(String?)`, so every validator reported an error
- FIX: a pre-selected country/state (`initialCountry`/`initialState`) now counts
  as the form value, so "required" validators pass
- FIX: selecting a state whose name appears twice in one country (e.g. Zagreb in
  Croatia, Chiayi in Taiwan) no longer throws a DropdownButton assertion
- FIX: `Form.reset()` no longer throws (the picker keeps its current selection)
- FIX: changes to `countryFilter`, `initialCountry` and `initialState` after the
  first build are now applied
- FIX: `countryFilter` is now case-insensitive (`["gh"]` works)
- FIX: long country names are truncated with an ellipsis instead of overflowing
- FIX: SDK constraints now match the APIs used (Flutter >=3.35, Dart >=3.9)
- RESILIENCE: if the country data fails to load, the error is reported through
  `FlutterError` and the next picker retries, instead of an unhandled error and
  a permanently empty list
- RESILIENCE: missing fields in the data no longer stop the list from loading
- PERF: bundled data trimmed from 1.6 MB to 273 KB (unused fields such as
  timezones, coordinates and translations removed), so apps are smaller and the
  first load decodes faster. If you read `country-state.json` directly, only the
  fields exposed by `Country` and `State` remain
- PERF: pickers that mount at the same time share a single data load
- PERF: dropdown items are built once instead of on every selection
- DEV: tests added; `flutter_lints` updated to 6.0; `tool/slim_country_data.dart`
  regenerates the data file from a full dump

## 0.1.2

- DOCS: added dartdoc comments across public API (widgets, models, and helpers)
- FIX: replaced deprecated `DropdownButtonFormField.value` with `initialValue`

## 0.1.1

- DOCS: removed internal screenshot note from README
- DOCS: switched screenshot links to absolute GitHub raw URLs for reliable pub.dev rendering
- META: improved package description wording in `pubspec.yaml`

## 0.1.0

- NEW: `initialCountry` — pre-select a country by name or ISO2 code on mount
- NEW: `initialState` — pre-select a state by name or state code (requires `initialCountry`)
- NEW: `showStateField` — hide the state dropdown for country-only pickers
- NEW: `enabled` — make both dropdowns read-only (e.g. review screens)
- NEW: `countryFilter` — restrict the country list to a subset by name or ISO2 code
- PERF: JSON asset is now decoded once per session (static cache) instead of on every mount
- FIX: deprecated `Color.withOpacity` replaced with `withValues(alpha:)`
- EXAMPLES: split into separate files; added Pre-selected, Country Only, and Filtered (G7 / BRICS / ECOWAS) tabs

## 0.0.6

- FIX: Reset state dropdown when country changes to prevent null value error

## 0.0.5

- HINT TEXT FOR COUNTRY AND STATE (👋 @julianasalafia )
- Validation for Country and State

## 0.0.3

- ADDED COMMENTS AND COMPLETE DOCUMENTATION

## 0.0.2

- ADDED InputDecoration as Param

## 0.0.1

- Initial release
