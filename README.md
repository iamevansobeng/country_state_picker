### Description

A Flutter package that lets users select a country and state/region, using dropdowns or an optional searchable bottom sheet. Supports iOS, Android, and Web.

Requires Flutter 3.35 or newer.

---

### Screenshots

|              Basic              |                 Pre-selected                  |                 Country Only                  |               Filtered                |
| :-----------------------------: | :-------------------------------------------: | :-------------------------------------------: | :-----------------------------------: |
| ![Basic](https://raw.githubusercontent.com/iamevansobeng/country_state_picker/stable/screenshots/basic.png) | ![Pre-selected](https://raw.githubusercontent.com/iamevansobeng/country_state_picker/stable/screenshots/pre_selected.png) | ![Country Only](https://raw.githubusercontent.com/iamevansobeng/country_state_picker/stable/screenshots/country_only.png) | ![Filtered](https://raw.githubusercontent.com/iamevansobeng/country_state_picker/stable/screenshots/filtered.png) |

---

### Features

- Select Country with emoji flag
- Select State / Region for the chosen country
- Pre-select initial country and state on first load
- Hide the state dropdown (country-only mode)
- Disable / read-only mode
- Filter the country list to a custom subset
- Validate country and state on form submission
- Optional search sheet: find countries by name, ISO2 or ISO3 code, and states by name or code
- Small and fast: ~270 KB of bundled data, loaded once and shared by every picker

### Parameters

| Param              | Required |       Default        |         Type         | Description                                                         |
| ------------------ | :------: | :------------------: | :------------------: | ------------------------------------------------------------------- |
| `onCountryChanged` |    ✅    |          —           |  `Function(String)`  | Called when the user selects a country                              |
| `onStateChanged`   |    ✅    |          —           |  `Function(String)`  | Called when the user selects a state                                |
| `initialCountry`   |    ❌    |          —           |      `String?`       | Pre-select a country by name ("Ghana") or ISO2 code ("GH")          |
| `initialState`     |    ❌    |          —           |      `String?`       | Pre-select a state by name or state code. Requires `initialCountry` |
| `showStateField`   |    ❌    |        `true`        |        `bool`        | Set to `false` to hide the state dropdown (country-only mode)       |
| `enabled`          |    ❌    |        `true`        |        `bool`        | Set to `false` to make both dropdowns read-only                     |
| `countryFilter`    |    ❌    |          —           |   `List<String>?`    | Limit the country list to specific countries by name or ISO2 code (case-insensitive) |
| `searchable`       |    ❌    |       `false`        |        `bool`        | Open a searchable bottom sheet instead of a dropdown                |
| `searchHintText`   |    ❌    |       "Search"       |      `String?`       | Placeholder for the search box                                      |
| `noSearchResultsText` |  ❌    |     "No results"     |      `String?`       | Shown when a search matches nothing                                 |
| `countryLabel`     |    ❌    |   Label("Country")   |      `Widget?`       | Widget rendered above the country dropdown                          |
| `stateLabel`       |    ❌    |    Label("State")    |      `Widget?`       | Widget rendered above the state dropdown                            |
| `countryHintText`  |    ❌    |   "Choose Country"   |      `String?`       | Hint text for the country dropdown                                  |
| `stateHintText`    |    ❌    |    "Choose State"    |      `String?`       | Hint text for the state dropdown                                    |
| `noStateFoundText` |    ❌    |  "No States Found"   |      `String?`       | Shown when the selected country has no states                       |
| `countryValidator` |    ❌    |          —           | `ValidatorFunction?` | Validate the country on form submit. Gets the country name or `null`; return an error or `null` |
| `stateValidator`   |    ❌    |          —           | `ValidatorFunction?` | Validate the state on form submit. Gets the state name or `null`; return an error or `null`     |
| `onCountryTap`     |    ❌    |          —           |   `VoidCallback?`    | Called when the country dropdown is tapped                          |
| `onStateTap`       |    ❌    |          —           |   `VoidCallback?`    | Called when the state dropdown is tapped                            |
| `inputDecoration`  |    ❌    |    built-in style    |  `InputDecoration?`  | Custom decoration applied to both dropdowns                         |
| `flagSize`         |    ❌    |         22.0         |      `double?`       | Size of the flag emoji on the selected-value label                  |
| `listFlagSize`     |    ❌    |         22.0         |      `double?`       | Size of the flag emoji in the dropdown list                         |
| `hintTextStyle`    |    ❌    |          —           |     `TextStyle?`     | Text style for hint / selected-value text                           |
| `itemTextStyle`    |    ❌    |          —           |     `TextStyle?`     | Text style for dropdown list items                                  |
| `dropdownColor`    |    ❌    |   Colors.grey[100]   |       `Color?`       | Background color of the dropdown list                               |
| `elevation`        |    ❌    |          0           |        `int?`        | Elevation of the dropdown list                                      |
| `isExpanded`       |    ❌    |        `true`        |       `bool?`        | Whether the dropdown fills its parent width                         |
| `divider`          |    ❌    | SizedBox(height: 10) |      `Widget?`       | Widget between the country and state fields                         |

### How To Use

1. Import the package

   ```dart
   import 'package:country_state_picker/country_state_picker.dart';
   ```

2. Basic usage

   ```dart
   CountryStatePicker(
     onCountryChanged: (country) => setState(() => _country = country),
     onStateChanged:  (state)   => setState(() => _state   = state),
   )
   ```

3. Pre-select Ghana / Ashanti on load

   ```dart
   CountryStatePicker(
     initialCountry: 'GH',      // or "Ghana"
     initialState:  'Ashanti',  // or state code
     onCountryChanged: (ct) => setState(() => _country = ct),
     onStateChanged:  (st) => setState(() => _state   = st),
   )
   ```

4. Country-only picker (no state dropdown)

   ```dart
   CountryStatePicker(
     showStateField: false,
     onCountryChanged: (ct) => setState(() => _country = ct),
     onStateChanged:  (_)  {},
   )
   ```

5. Restrict to specific countries

   ```dart
   CountryStatePicker(
     countryFilter: const ['GH', 'NG', 'KE', 'ZA'],
     onCountryChanged: (ct) => setState(() => _country = ct),
     onStateChanged:  (st) => setState(() => _state   = st),
   )
   ```

6. Searchable picker with validation

   ```dart
   Form(
     key: _formKey,
     child: CountryStatePicker(
       searchable: true,
       countryValidator: (v) => v == null ? 'Pick a country' : null,
       stateValidator:   (v) => v == null ? 'Pick a state'   : null,
       onCountryChanged: (ct) => setState(() => _country = ct),
       onStateChanged:   (st) => setState(() => _state   = st),
     ),
   )
   ```

---

### Todo

- [x] Select Country
- [x] Select State
- [x] Validate Country and State
- [x] Pre-select initial values
- [x] Country-only mode
- [x] Read-only / disabled mode
- [x] Country filter
- [x] Searchable picker
- [ ] Select City

---

### Releasing

Publishing to pub.dev is automated by [`.github/workflows/publish.yml`](.github/workflows/publish.yml).

1. Bump `version:` in `pubspec.yaml` and add a matching entry to `CHANGELOG.md`.
2. Merge the change to `stable` (CI must pass).
3. Tag the merge commit on `stable` and push the tag:

   ```bash
   git tag vX.Y.Z && git push origin vX.Y.Z
   ```

The tag must equal the pubspec version with a `v` prefix (`v0.3.0` for `version: 0.3.0`), or the workflow stops before publishing.
