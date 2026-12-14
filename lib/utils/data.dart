import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/country.dart';

/// Asset key of the bundled country/state data.
const String countryStateAssetKey =
    'packages/country_state_picker/lib/utils/country-state.json';

Future<List<Country>>? _pending;

/// Loads the bundled country list once per app session.
///
/// Every caller shares the same [Future], so pickers that mount at the same
/// time decode the asset only once. If loading fails the cache is cleared, so
/// the next call tries again instead of returning the same error forever.
Future<List<Country>> loadCountries() {
  return _pending ??= _load().catchError((Object error, StackTrace stack) {
    _pending = null;
    Error.throwWithStackTrace(error, stack);
  });
}

Future<List<Country>> _load() async {
  final raw = await rootBundle.loadString(countryStateAssetKey);
  final list = jsonDecode(raw) as List;
  return List.unmodifiable(
    list.map((ct) => Country.fromJson(ct as Map<String, dynamic>)),
  );
}

/// Clears the cached country list. For tests only.
@visibleForTesting
void resetCountryCache() => _pending = null;
