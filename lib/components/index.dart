// Small shared widgets. The search sheet lives in search_sheet.dart.
import 'package:flutter/material.dart';

/// Lightweight label widget used above dropdown fields.
class Label extends StatelessWidget {
  /// Creates a [Label].
  const Label({super.key, required this.title});

  /// Label text.
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: Colors.black54,
        ),
      ),
    );
  }
}

/// Returns a [Text] widget for hint content.
Text hintText(String text, {TextStyle? style}) {
  return Text(text, style: style);
}
