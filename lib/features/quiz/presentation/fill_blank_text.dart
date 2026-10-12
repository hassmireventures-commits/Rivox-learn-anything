import 'package:flutter/material.dart';

/// Draws `_____` as a gap in the sentence, not as a line after it.
class FillBlankText extends StatelessWidget {
  const FillBlankText({
    super.key,
    required this.text,
    required this.style,
  });

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (!text.contains('_____')) {
      return Text(text, style: style);
    }
    final parts = text.split('_____');
    final gap = style.copyWith(
      decoration: TextDecoration.underline,
      decorationThickness: 2,
    );
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            TextSpan(text: parts[i]),
            if (i < parts.length - 1)
              TextSpan(text: '        ', style: gap),
          ],
        ],
      ),
    );
  }
}
