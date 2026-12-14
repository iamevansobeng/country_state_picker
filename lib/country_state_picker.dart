/// A country and state/region picker for Flutter forms.
library;

import 'dart:math' as math;

import 'package:country_state_picker/models/country.dart';
import 'package:country_state_picker/models/state.dart' as model;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'components/index.dart';
import 'components/search_sheet.dart';
import 'utils/data.dart';
import 'utils/index.dart';

/// A form-friendly country and state/region picker widget.
///
/// The widget loads country/state data from a bundled JSON asset and renders
/// dropdown inputs, or a searchable bottom sheet when [searchable] is `true`.
/// Use [onCountryChanged] and [onStateChanged] to receive selected values in
/// your parent widget.
class CountryStatePicker extends StatefulWidget {
  /// Creates a [CountryStatePicker].
  const CountryStatePicker({
    super.key,
    required this.onCountryChanged,
    required this.onStateChanged,
    this.onCountryTap,
    this.onStateTap,
    this.flagSize,
    this.listFlagSize,
    this.hintTextStyle,
    this.itemTextStyle,
    this.dropdownColor,
    this.elevation,
    this.isExpanded,
    this.divider,
    this.inputDecoration,
    this.countryLabel,
    this.stateLabel,
    this.countryHintText,
    this.stateHintText,
    this.noStateFoundText,
    this.stateValidator,
    this.countryValidator,
    this.initialCountry,
    this.initialState,
    this.showStateField = true,
    this.enabled = true,
    this.countryFilter,
    this.searchable = false,
    this.searchHintText,
    this.noSearchResultsText,
  });

  /// Called when the selected country changes.
  final ValueChanged<String> onCountryChanged;

  /// Called when the selected state/region changes.
  final ValueChanged<String> onStateChanged;

  /// Validator for the country field. Receives the selected country name.
  final ValidatorFunction? countryValidator;

  /// Validator for the state field. Receives the selected state name.
  final ValidatorFunction? stateValidator;

  /// Called when the country field is tapped.
  final VoidCallback? onCountryTap;

  /// Called when the state field is tapped.
  final VoidCallback? onStateTap;

  /// Decoration applied to both form fields.
  final InputDecoration? inputDecoration;

  /// Emoji flag size for the selected country label.
  final double? flagSize;

  /// Emoji flag size for items in the country list.
  final double? listFlagSize;

  /// Text style used by selected/hint text in the fields.
  final TextStyle? hintTextStyle;

  /// Text style used by list items.
  final TextStyle? itemTextStyle;

  /// Background color for dropdown menus and the search sheet.
  final Color? dropdownColor;

  /// Elevation used by dropdown menus.
  final int? elevation;

  /// Whether dropdowns should expand to fill available width.
  final bool? isExpanded;

  /// Widget placed between the country and state fields.
  final Widget? divider;

  /// Widget rendered above the country field.
  final Widget? countryLabel;

  /// Widget rendered above the state field.
  final Widget? stateLabel;

  /// Hint text for the country field.
  final String? countryHintText;

  /// Hint text for the state field.
  final String? stateHintText;

  /// Text shown when a selected country has no states.
  final String? noStateFoundText;

  /// Pre-select a country by its name or ISO2 code (e.g. "United States" or
  /// "US"). If this changes later, the picker moves to the new country.
  final String? initialCountry;

  /// Pre-select a state by its name or state code. Only applied when
  /// [initialCountry] is also set.
  final String? initialState;

  /// Whether to show the state field. Defaults to `true`.
  final bool showStateField;

  /// Whether both fields are interactive. Defaults to `true`.
  final bool enabled;

  /// When provided, only countries whose name or ISO2 code appears in this
  /// list will be shown (case-insensitive). Example: `["US", "CA", "GB"]` or
  /// `["United States"]`.
  final List<String>? countryFilter;

  /// When `true`, tapping a field opens a bottom sheet with a search box
  /// instead of a dropdown menu. Countries can be found by name, ISO2 or ISO3
  /// code; states by name or state code. Defaults to `false`.
  final bool searchable;

  /// Placeholder for the search box when [searchable] is `true`.
  /// Defaults to "Search".
  final String? searchHintText;

  /// Text shown when a search matches nothing. Defaults to "No results".
  final String? noSearchResultsText;

  @override
  State<CountryStatePicker> createState() => _CountryStatePickerState();
}

class _CountryStatePickerState extends State<CountryStatePicker> {
  static const _defaultTextStyle = TextStyle(color: Colors.black, fontSize: 16);

  List<Country> _all = const [];
  List<Country> _countries = const [];
  Country? _country;
  model.State? _state;

  // Dropdown items are rebuilt only when their inputs change, not on every
  // selection: the country list alone is ~250 rows.
  List<DropdownMenuItem<Country>>? _countryItemsCache;
  List<Widget>? _countrySelectedCache;
  List<DropdownMenuItem<model.State>>? _stateItemsCache;
  List<Widget>? _stateSelectedCache;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<Country> all;
    try {
      all = await loadCountries();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'country_state_picker',
          context: ErrorDescription('while loading the bundled country data'),
        ),
      );
      return;
    }
    if (!mounted) return;

    final countries = _applyFilter(all);
    final country = _findCountry(countries, widget.initialCountry);
    final state = country == null
        ? null
        : _findState(country, widget.initialState);

    setState(() {
      _all = all;
      _countries = countries;
      _country = country;
      _state = state;
      _clearCaches();
    });

    // Fire callbacks for pre-selected values so the parent stays in sync.
    if (country != null) widget.onCountryChanged(country.name);
    if (state != null) widget.onStateChanged(state.name);
  }

  @override
  void didUpdateWidget(CountryStatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.listFlagSize != widget.listFlagSize ||
        oldWidget.flagSize != widget.flagSize ||
        oldWidget.itemTextStyle != widget.itemTextStyle ||
        oldWidget.hintTextStyle != widget.hintTextStyle) {
      _clearCaches();
    }

    // Before the data has loaded, _load() will read the latest props itself.
    if (_all.isEmpty) return;

    if (!listEquals(oldWidget.countryFilter, widget.countryFilter)) {
      _countries = _applyFilter(_all);
      _clearCaches();
      if (_country != null && !_countries.contains(_country)) {
        _country = null;
        _state = null;
      }
    }

    if (oldWidget.initialCountry != widget.initialCountry ||
        oldWidget.initialState != widget.initialState) {
      final country = _findCountry(_countries, widget.initialCountry);
      if (country == null) return;
      final state = _findState(country, widget.initialState);
      final countryChanged = !identical(country, _country);
      final stateChanged = state != null && !identical(state, _state);
      if (!countryChanged && !stateChanged) return;

      if (countryChanged) {
        _country = country;
        _stateItemsCache = null;
        _stateSelectedCache = null;
      }
      _state = state;

      // didUpdateWidget runs during build; notifying the parent now would
      // make it call setState mid-build, so wait for the frame to finish.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (countryChanged) widget.onCountryChanged(country.name);
        if (state != null) widget.onStateChanged(state.name);
      });
    }
  }

  List<Country> _applyFilter(List<Country> all) {
    final filter = widget.countryFilter;
    if (filter == null || filter.isEmpty) return all;
    final wanted = {for (final f in filter) f.trim().toLowerCase()};
    return all
        .where(
          (c) =>
              wanted.contains(c.name.toLowerCase()) ||
              wanted.contains(c.iso2.toLowerCase()),
        )
        .toList(growable: false);
  }

  static Country? _findCountry(List<Country> countries, String? query) {
    if (query == null) return null;
    final q = query.trim().toLowerCase();
    for (final c in countries) {
      if (c.name.toLowerCase() == q || c.iso2.toLowerCase() == q) return c;
    }
    return null;
  }

  static model.State? _findState(Country country, String? query) {
    if (query == null) return null;
    final q = query.trim().toLowerCase();
    for (final s in country.states) {
      if (s.name.toLowerCase() == q || s.stateCode.toLowerCase() == q) {
        return s;
      }
    }
    return null;
  }

  void _clearCaches() {
    _countryItemsCache = null;
    _countrySelectedCache = null;
    _stateItemsCache = null;
    _stateSelectedCache = null;
  }

  void _selectCountry(Country? country) {
    // Form.reset() and re-picking the current country both land here with the
    // value already selected; that is not a change.
    if (identical(country, _country)) return;
    setState(() {
      _country = country;
      _state = null;
      _stateItemsCache = null;
      _stateSelectedCache = null;
    });
    if (country != null) widget.onCountryChanged(country.name);
  }

  void _selectState(model.State? state) {
    if (identical(state, _state)) return;
    setState(() => _state = state);
    if (state != null) widget.onStateChanged(state.name);
  }

  FormFieldValidator<T>? _validator<T>(
    ValidatorFunction? validator,
    String? Function(T? value) nameOf,
  ) {
    if (validator == null) return null;
    return (value) => validator(nameOf(value));
  }

  // ---------------------------------------------------------------------------
  // Shared pieces
  // ---------------------------------------------------------------------------

  Widget _countryRow(Country c, {double? flagSize, TextStyle? style}) {
    return Row(
      children: [
        Text(c.emoji, style: TextStyle(fontSize: flagSize ?? 22)),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            c.name,
            style: style ?? _defaultTextStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _selectedCountryRow(Country c) =>
      _countryRow(c, flagSize: widget.flagSize, style: widget.hintTextStyle);

  Widget _selectedStateText(model.State s) =>
      Text(s.name, style: widget.hintTextStyle ?? _defaultTextStyle);

  Widget get _countryHint => _country != null
      ? _selectedCountryRow(_country!)
      : hintText(
          widget.countryHintText ?? 'Choose Country',
          style: widget.hintTextStyle,
        );

  Widget get _stateHint {
    if (_state != null) return _selectedStateText(_state!);
    if (_country != null && _country!.states.isEmpty) {
      return Text(widget.noStateFoundText ?? 'No States Found');
    }
    return hintText(
      widget.stateHintText ?? 'Choose State',
      style: widget.hintTextStyle,
    );
  }

  InputDecoration get _decoration =>
      widget.inputDecoration ?? defaultInputDecoration;

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.countryLabel ?? const Label(title: 'Country'),
        if (widget.searchable)
          _buildSearchableCountry(context)
        else
          _buildCountryDropdown(),
        if (widget.showStateField) ...[
          widget.divider ?? const SizedBox(height: 10),
          widget.stateLabel ?? const Label(title: 'State'),
          if (widget.searchable)
            _buildSearchableState(context)
          else
            _buildStateDropdown(),
        ],
      ],
    );
  }

  Widget _buildCountryDropdown() {
    return DropdownButtonFormField<Country>(
      // The field mirrors _country: Flutter re-syncs the form value whenever
      // initialValue changes, so validators see pre-selected values too.
      initialValue: _country,
      validator: _validator<Country>(widget.countryValidator, (c) => c?.name),
      decoration: _decoration,
      // Shown when the field is disabled, so read-only pickers still display
      // the selection.
      hint: _countryHint,
      dropdownColor: widget.dropdownColor ?? Colors.grey.shade100,
      elevation: widget.elevation ?? 0,
      isExpanded: widget.isExpanded ?? true,
      // Passing null to onChanged causes Flutter to render the field disabled.
      onTap: widget.enabled ? widget.onCountryTap : null,
      onChanged: widget.enabled ? _selectCountry : null,
      selectedItemBuilder: (_) => _countrySelectedCache ??= [
        for (final c in _countries) _selectedCountryRow(c),
      ],
      items: _countryItemsCache ??= [
        for (final c in _countries)
          DropdownMenuItem(
            value: c,
            child: _countryRow(
              c,
              flagSize: widget.listFlagSize,
              style: widget.itemTextStyle,
            ),
          ),
      ],
    );
  }

  Widget _buildStateDropdown() {
    final states = _country?.states ?? const <model.State>[];
    return DropdownButtonFormField<model.State>(
      // A new field per country, so errors from the previous country clear.
      key: ValueKey(('state', _country)),
      initialValue: _state,
      validator: _validator<model.State>(widget.stateValidator, (s) => s?.name),
      decoration: _decoration,
      hint: _stateHint,
      dropdownColor: widget.dropdownColor ?? Colors.grey.shade100,
      elevation: widget.elevation ?? 0,
      isExpanded: widget.isExpanded ?? true,
      onTap: widget.enabled ? widget.onStateTap : null,
      onChanged: widget.enabled && _country != null ? _selectState : null,
      // Values are State objects, not names: some countries have two states
      // with the same name (e.g. Zagreb in Croatia).
      selectedItemBuilder: (_) => _stateSelectedCache ??= [
        for (final s in states) _selectedStateText(s),
      ],
      items: _stateItemsCache ??= [
        for (final s in states)
          DropdownMenuItem(
            value: s,
            child: Text(
              s.name,
              style: widget.itemTextStyle ?? _defaultTextStyle,
            ),
          ),
      ],
    );
  }

  Widget _buildSearchableCountry(BuildContext context) {
    return _SearchableField<Country>(
      // Remount when the selection changes so the form value follows it.
      key: ValueKey(('country', _country)),
      value: _country,
      enabled: widget.enabled && _countries.isNotEmpty,
      decoration: _decoration,
      display: _countryHint,
      showsHint: _country == null,
      validator: _validator<Country>(widget.countryValidator, (c) => c?.name),
      onTap: () async {
        widget.onCountryTap?.call();
        final picked = await showSearchSheet<Country>(
          context: context,
          items: _countries,
          selected: _country,
          labelOf: (c) => c.name,
          extraSearchTermsOf: (c) => [c.iso2, c.iso3],
          leadingOf: (c) => Text(
            c.emoji,
            style: TextStyle(fontSize: widget.listFlagSize ?? 22),
          ),
          searchHintText: widget.searchHintText,
          noResultsText: widget.noSearchResultsText,
          itemTextStyle: widget.itemTextStyle,
          backgroundColor: widget.dropdownColor,
        );
        if (picked != null && mounted) _selectCountry(picked);
      },
    );
  }

  Widget _buildSearchableState(BuildContext context) {
    final states = _country?.states ?? const <model.State>[];
    return _SearchableField<model.State>(
      key: ValueKey(('state', _country, _state)),
      value: _state,
      enabled: widget.enabled && states.isNotEmpty,
      decoration: _decoration,
      display: _stateHint,
      showsHint: _state == null,
      validator: _validator<model.State>(widget.stateValidator, (s) => s?.name),
      onTap: () async {
        widget.onStateTap?.call();
        final picked = await showSearchSheet<model.State>(
          context: context,
          items: states,
          selected: _state,
          labelOf: (s) => s.name,
          extraSearchTermsOf: (s) => [s.stateCode],
          searchHintText: widget.searchHintText,
          noResultsText: widget.noSearchResultsText,
          itemTextStyle: widget.itemTextStyle,
          backgroundColor: widget.dropdownColor,
        );
        if (picked != null && mounted) _selectState(picked);
      },
    );
  }
}

/// A tappable form field that shows the current selection and defers picking
/// to [onTap]. Used when [CountryStatePicker.searchable] is `true`.
class _SearchableField<T> extends StatelessWidget {
  const _SearchableField({
    super.key,
    required this.value,
    required this.enabled,
    required this.decoration,
    required this.display,
    required this.showsHint,
    required this.validator,
    required this.onTap,
  });

  final T? value;
  final bool enabled;
  final InputDecoration decoration;
  final Widget display;
  final bool showsHint;
  final FormFieldValidator<T>? validator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FormField<T>(
      initialValue: value,
      validator: validator,
      enabled: enabled,
      builder: (field) {
        // Mirrors DropdownButtonFormField: 16px text, vertically centred in
        // InputDecorator's 48px minimum, arrow placed like the dropdown's.
        final effective = decoration.applyDefaults(theme.inputDecorationTheme);
        final boxed =
            (effective.filled ?? false) ||
            (effective.border?.isOutline ?? false);
        final endMargin = boxed ? 12.0 : 0.0;
        final padV =
            effective.contentPadding
                ?.resolve(Directionality.of(context))
                .vertical ??
            0;
        // Centre the selection within the 48px minimum, as the dropdown does.
        final contentHeight = math.max(24.0, kMinInteractiveDimension - padV);
        return InkWell(
          onTap: enabled ? onTap : null,
          child: InputDecorator(
            decoration: effective.copyWith(
              errorText: field.errorText,
              enabled: enabled,
              suffixIconConstraints: BoxConstraints(
                minWidth: 24 + endMargin,
                minHeight: 24,
              ),
              suffixIcon: Padding(
                padding: EdgeInsetsDirectional.only(end: endMargin),
                child:
                    decoration.suffixIcon ??
                    Icon(
                      Icons.arrow_drop_down,
                      // Same colours DropdownButton uses for its arrow.
                      color: switch ((theme.brightness, enabled)) {
                        (Brightness.light, true) => Colors.grey.shade700,
                        (Brightness.light, false) => Colors.grey.shade400,
                        (Brightness.dark, true) => Colors.white70,
                        (Brightness.dark, false) => Colors.white10,
                      },
                    ),
              ),
            ),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.titleMedium!.merge(
                showsHint ? TextStyle(color: theme.hintColor) : null,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: contentHeight),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: display,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
