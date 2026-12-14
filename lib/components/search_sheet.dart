import 'package:flutter/material.dart';

/// Opens a bottom sheet with a search field and a filtered list of [items].
///
/// Resolves to the tapped item, or `null` if the sheet was dismissed.
Future<T?> showSearchSheet<T extends Object>({
  required BuildContext context,
  required List<T> items,
  required String Function(T item) labelOf,
  List<String> Function(T item)? extraSearchTermsOf,
  Widget Function(T item)? leadingOf,
  T? selected,
  String? searchHintText,
  String? noResultsText,
  TextStyle? itemTextStyle,
  Color? backgroundColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: backgroundColor,
    builder: (_) => _SearchSheet<T>(
      items: items,
      labelOf: labelOf,
      extraSearchTermsOf: extraSearchTermsOf,
      leadingOf: leadingOf,
      selected: selected,
      searchHintText: searchHintText ?? 'Search',
      noResultsText: noResultsText ?? 'No results',
      itemTextStyle: itemTextStyle,
    ),
  );
}

class _SearchSheet<T extends Object> extends StatefulWidget {
  const _SearchSheet({
    required this.items,
    required this.labelOf,
    required this.extraSearchTermsOf,
    required this.leadingOf,
    required this.selected,
    required this.searchHintText,
    required this.noResultsText,
    required this.itemTextStyle,
  });

  final List<T> items;
  final String Function(T) labelOf;
  final List<String> Function(T)? extraSearchTermsOf;
  final Widget Function(T)? leadingOf;
  final T? selected;
  final String searchHintText;
  final String noResultsText;
  final TextStyle? itemTextStyle;

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T extends Object> extends State<_SearchSheet<T>> {
  // Folded search keys are computed once per sheet, not on every keystroke.
  late final List<String> _labels = [
    for (final item in widget.items) foldForSearch(widget.labelOf(item)),
  ];
  late final List<List<String>> _extras = [
    for (final item in widget.items)
      [
        for (final t
            in widget.extraSearchTermsOf?.call(item) ?? const <String>[])
          foldForSearch(t),
      ],
  ];
  late List<T> _visible = widget.items;

  void _onQueryChanged(String query) {
    final q = foldForSearch(query.trim());
    setState(() {
      if (q.isEmpty) {
        _visible = widget.items;
        return;
      }
      // Names that start with the query come first, then names that contain
      // it anywhere, then exact matches on extra terms such as ISO codes.
      final starts = <T>[];
      final contains = <T>[];
      for (var i = 0; i < widget.items.length; i++) {
        final label = _labels[i];
        if (label.startsWith(q)) {
          starts.add(widget.items[i]);
        } else if (label.contains(q) || _extras[i].contains(q)) {
          contains.add(widget.items[i]);
        }
      }
      _visible = [...starts, ...contains];
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: _onQueryChanged,
                onSubmitted: (_) {
                  if (_visible.length == 1) {
                    Navigator.of(context).pop(_visible.single);
                  }
                },
                decoration: InputDecoration(
                  hintText: widget.searchHintText,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: _visible.isEmpty
                  ? Center(child: Text(widget.noResultsText))
                  : ListView.builder(
                      itemCount: _visible.length,
                      itemBuilder: (context, i) {
                        final item = _visible[i];
                        final isSelected = identical(item, widget.selected);
                        return ListTile(
                          leading: widget.leadingOf?.call(item),
                          title: Text(
                            widget.labelOf(item),
                            style: widget.itemTextStyle,
                          ),
                          trailing: isSelected ? const Icon(Icons.check) : null,
                          selected: isSelected,
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

const _accents = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ā': 'a',
  'ç': 'c',
  'č': 'c',
  'ć': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ē': 'e',
  'ė': 'e',
  'ę': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ī': 'i',
  'ñ': 'n',
  'ń': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'ō': 'o',
  'ő': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ū': 'u',
  'ű': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'š': 's',
  'ś': 's',
  'ș': 's',
  'ş': 's',
  'ž': 'z',
  'ź': 'z',
  'ż': 'z',
  'ł': 'l',
  'đ': 'd',
  'ð': 'd',
  'ř': 'r',
  'ț': 't',
  'ţ': 't',
  'ğ': 'g',
  'ß': 'ss',
  'æ': 'ae',
  'œ': 'oe',
  '’': "'",
  '‘': "'",
};

/// Lower-cases [s] and strips common Latin accents, so "cote" finds
/// "Côte d'Ivoire" and "curacao" finds "Curaçao".
String foldForSearch(String s) {
  final lower = s.toLowerCase();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    buf.write(_accents[ch] ?? ch);
  }
  return buf.toString();
}
