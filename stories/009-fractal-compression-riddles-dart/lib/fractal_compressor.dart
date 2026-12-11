/// Fractalized string compressor that recursively finds and replaces
/// repeated substrings with unique rule symbols, storing the rules.
/// This exploits self-similarity (fractal style), not just RLE.
/// For this playful demo, only ASCII strings, and rules use '$' plus A-Z.
///
/// Compressed form:
/// {
///   "rules": [("A", "pattern"), ("B", "pattern with $A", ...)],
///   "root": "string with $A, $B etc"
/// }
///
/// Example:
///   input:  "abababcabababc"
///   could compress as
///     rules: [("A", "ab"), ("B", "$A$A$c")]
///     root: "$B$B"
///
/// The decoder can reverse this.
class FractalCompressor {
  /// Compresses [input] by extracting repeated substrings recursively.
  /// Returns a FractalCompressed object storing rules and root.
  FractalCompressed compress(String input) {
    var rules = <String, String>{};
    var ruleNames = _RuleNameGenerator();
    String compressed = _compressRecursive(input, rules, ruleNames, minLen: 2);
    return FractalCompressed(
      rules: Map.from(rules),
      root: compressed,
    );
  }

  /// Finds the most frequent repeated substring of length >= minLen,
  /// replaces all non-overlapping occurrences with a rule symbol,
  /// and recurses on the new string and rule values.
  String _compressRecursive(
    String input,
    Map<String, String> rules,
    _RuleNameGenerator ruleNames, {
    int minLen = 2,
    int maxRules = 26,
  }) {
    if (rules.length >= maxRules || input.length < minLen * 2) {
      return input;
    }

    // Find best repeated substring
    final best = _findBestRepeatedSubstring(input, minLen);
    if (best == null) return input;

    final ruleSymbol = ruleNames.next();
    final pattern = best.substring;

    // Replace all non-overlapping occurrences with rule symbol
    final replaced = _replaceAllNonOverlapping(input, pattern, '\$${ruleSymbol}');

    // Recursively compress the pattern (for nested self-similarity)
    String compressedPattern = _compressRecursive(pattern, rules, ruleNames, minLen: minLen);

    rules[ruleSymbol] = compressedPattern;

    // Recurse on the replaced string
    return _compressRecursive(replaced, rules, ruleNames, minLen: minLen);
  }

  /// Finds the most frequent repeated substring of length >= minLen.
  /// Returns null if none found. Only considers non-overlapping repeats.
  _RepeatedSubstring? _findBestRepeatedSubstring(String input, int minLen) {
    final counts = <String, int>{};
    for (var len = input.length ~/ 2; len >= minLen; len--) {
      final seen = <String>{};
      for (var i = 0; i <= input.length - len; i++) {
        final sub = input.substring(i, i + len);
        if (seen.contains(sub)) continue;
        seen.add(sub);

        // Count non-overlapping occurrences
        final count = _countNonOverlapping(input, sub);
        if (count > 1) {
          counts[sub] = count;
        }
      }
      if (counts.isNotEmpty) {
        // Pick the substring with the most repeats, break ties by longest
        final best = counts.keys.reduce((a, b) {
          final cmp = counts[a]!.compareTo(counts[b]!);
          if (cmp != 0) return counts[a]! > counts[b]! ? a : b;
          return a.length >= b.length ? a : b;
        });
        return _RepeatedSubstring(best, counts[best]!);
      }
    }
    return null;
  }

  int _countNonOverlapping(String input, String sub) {
    int count = 0;
    int i = 0;
    while (i <= input.length - sub.length) {
      if (input.substring(i, i + sub.length) == sub) {
        count++;
        i += sub.length;
      } else {
        i++;
      }
    }
    return count;
  }

  String _replaceAllNonOverlapping(String input, String sub, String replacement) {
    final sb = StringBuffer();
    int i = 0;
    while (i <= input.length - sub.length) {
      if (input.substring(i, i + sub.length) == sub) {
        sb.write(replacement);
        i += sub.length;
      } else {
        sb.write(input[i]);
        i++;
      }
    }
    sb.write(input.substring(i));
    return sb.toString();
  }
}

/// Output of fractal compression: rules and root
class FractalCompressed {
  final Map<String, String> rules;
  final String root;
  FractalCompressed({required this.rules, required this.root});

  @override
  String toString() {
    final rulesList = rules.entries.map((e) => '\$${e.key}="${e.value}"').toList();
    return 'FractalCompressed(root="$root", rules={${rulesList.join(', ')}})';
  }
}

/// Helper: generates rule names $A, $B, ..., $Z
class _RuleNameGenerator {
  int _index = 0;
  static const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  String next() {
    if (_index >= _alphabet.length) {
      throw StateError('Too many rules (max 26)');
    }
    return _alphabet[_index++];
  }
}

/// Helper: (substring, count)
class _RepeatedSubstring {
  final String substring;
  final int count;
  _RepeatedSubstring(this.substring, this.count);
}

/// Decodes a fractal-compressed string object.
/// Minimal stub; full error detection and recursion will come later.
class FractalDecompressor {
  /// Decompresses a FractalCompressed object.
  /// (Stub: just returns the root for now.)
  String decompress(FractalCompressed compressed) {
    // Will implement recursive rule expansion & error detection later.
    return compressed.root;
  }
}
