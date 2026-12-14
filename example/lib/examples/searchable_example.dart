import 'package:country_state_picker/country_state_picker.dart';
import 'package:flutter/material.dart';

/// Searchable mode — tapping a field opens a bottom sheet with a search box.
class SearchableExample extends StatefulWidget {
  const SearchableExample({super.key});

  @override
  State<SearchableExample> createState() => _SearchableExampleState();
}

class _SearchableExampleState extends State<SearchableExample> {
  final _formKey = GlobalKey<FormState>();
  String? country;
  String? state;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tap a field and type — e.g. "gh", "DEU" or "curacao".',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            CountryStatePicker(
              searchable: true,
              searchHintText: 'Search by name or code',
              countryValidator: (v) => v == null ? 'Pick a country' : null,
              stateValidator: (v) => v == null ? 'Pick a state' : null,
              onCountryChanged: (ct) => setState(() {
                country = ct;
                state = null;
              }),
              onStateChanged: (st) => setState(() => state = st),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _formKey.currentState!.validate(),
              child: const Text('Validate'),
            ),
            const SizedBox(height: 24),
            if (country != null)
              Text('Country: $country', style: const TextStyle(fontSize: 16)),
            if (state != null)
              Text('State: $state', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
