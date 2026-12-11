/// Naive Run-Length Encoding (RLE) compressor for simple ASCII patterns.
/// Only works correctly for non-digit symbols (like Koch curve output).
class RleCompressor {
  /// Compresses [input] by replacing runs of the same character with count+char.
  /// Example: '--++---' => '2-2+3-'
  String compress(String input) {
    if (input.isEmpty) return '';
    final sb = StringBuffer();
    var last = input[0];
    var count = 1;
    for (var i = 1; i < input.length; i++) {
      if (input[i] == last) {
        count++;
      } else {
        sb.write('$count$last');
        last = input[i];
        count = 1;
      }
    }
    sb.write('$count$last');
    return sb.toString();
  }

  /// Decompresses an RLE string produced by [compress].
  /// Example: '2-2+3-' => '--++---'
  /// Throws FormatException for invalid input.
  String decompress(String input) {
    if (input.isEmpty) return '';
    final sb = StringBuffer();
    var i = 0;
    while (i < input.length) {
      // Read number
      if (i >= input.length || input.codeUnitAt(i) < 48 || input.codeUnitAt(i) > 57) {
        throw FormatException('Expected digit at position $i');
      }
      var countStr = '';
      while (i < input.length && input.codeUnitAt(i) >= 48 && input.codeUnitAt(i) <= 57) {
        countStr += input[i];
        i++;
      }
      if (i >= input.length) throw FormatException('Expected char after count at position $i');
      final count = int.parse(countStr);
      final char = input[i];
      for (var j = 0; j < count; j++) {
        sb.write(char);
      }
      i++;
    }
    return sb.toString();
  }
}
