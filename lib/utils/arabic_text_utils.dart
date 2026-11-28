import 'package:flutter/material.dart';

class ArabicTextUtils {
  static final RegExp _tashkeelRegex = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
  );

  /// Removes Arabic diacritics (tashkeel) and tatweel from [text].
  static String stripTashkeel(String text) {
    return text.replaceAll(_tashkeelRegex, '');
  }

  /// Normalizes Arabic text for tolerant full-text search.
  static String normalizeForSearch(String text) {
    return stripTashkeel(text)
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Builds a [TextSpan] highlighting all occurrences of [query] in [originalText],
  /// matching even when [originalText] contains tashkeel or hamza variations.
  static TextSpan buildHighlightedSpan({
    required String originalText,
    required String query,
    required TextStyle baseStyle,
    required TextStyle highlightStyle,
  }) {
    final normalizedQuery = normalizeForSearch(query);
    if (normalizedQuery.isEmpty) {
      return TextSpan(text: originalText, style: baseStyle);
    }

    // Build normalized string while keeping a map from normalized index -> original index.
    final normChars = StringBuffer();
    final origIndexMap = <int>[];

    for (var i = 0; i < originalText.length; i++) {
      final ch = originalText[i];
      if (_tashkeelRegex.hasMatch(ch)) {
        continue;
      }
      var norm = ch;
      if (ch == 'أ' || ch == 'إ' || ch == 'آ' || ch == 'ٱ') {
        norm = 'ا';
      } else if (ch == 'ة') {
        norm = 'ه';
      } else if (ch == 'ى' || ch == 'ئ') {
        norm = 'ي';
      } else if (ch == 'ؤ') {
        norm = 'و';
      }
      normChars.write(norm);
      origIndexMap.add(i);
    }

    final normalizedOriginal = normChars.toString();
    final spans = <TextSpan>[];
    var searchStart = 0;
    var lastOriginalEnd = 0;

    while (searchStart < normalizedOriginal.length) {
      final matchIndex = normalizedOriginal.indexOf(normalizedQuery, searchStart);
      if (matchIndex == -1) break;

      final origStart = origIndexMap[matchIndex];
      final lastMatchedNormIdx = matchIndex + normalizedQuery.length - 1;
      var origEnd = origIndexMap[lastMatchedNormIdx] + 1;

      // Include any trailing diacritics attached to the last matched letter.
      while (origEnd < originalText.length &&
          _tashkeelRegex.hasMatch(originalText[origEnd])) {
        origEnd++;
      }

      if (origStart > lastOriginalEnd) {
        spans.add(
          TextSpan(
            text: originalText.substring(lastOriginalEnd, origStart),
            style: baseStyle,
          ),
        );
      }
      spans.add(
        TextSpan(
          text: originalText.substring(origStart, origEnd),
          style: highlightStyle,
        ),
      );

      lastOriginalEnd = origEnd;
      searchStart = matchIndex + normalizedQuery.length;
    }

    if (lastOriginalEnd < originalText.length) {
      spans.add(
        TextSpan(
          text: originalText.substring(lastOriginalEnd),
          style: baseStyle,
        ),
      );
    }

    return TextSpan(children: spans.isEmpty ? [TextSpan(text: originalText, style: baseStyle)] : spans);
  }
}
