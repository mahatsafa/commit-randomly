import 'package:fractal_compression_riddles/fractal_compressor.dart';
import 'package:test/test.dart';

void main() {
  group('FractalDecompressor', () {
    final decompressor = FractalDecompressor();

    test('decompresses nested rules correctly', () {
      final compressed = FractalCompressed(
        rules: {
          'A': 'ab',
          'B': '\$A\$A',
        },
        root: '\$Bc',
      );
      expect(decompressor.decompress(compressed), equals('ababc'));
    });

    test('throws FormatException when a subpattern rule is missing', () {
      final compressed = FractalCompressed(
        rules: {'A': 'ab'},
        root: '\$A\$B',
      );
      expect(
        () => decompressor.decompress(compressed),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Missing subpattern rule for symbol \$B'),
        )),
      );
    });

    test('throws FormatException when circular rule reference occurs', () {
      final compressed = FractalCompressed(
        rules: {
          'A': '\$B',
          'B': '\$A',
        },
        root: '\$A',
      );
      expect(
        () => decompressor.decompress(compressed),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Circular rule reference'),
        )),
      );
    });

    test('throws FormatException when exceeding max depth', () {
      final compressed = FractalCompressed(
        rules: {
          'A': 'x',
        },
        root: '\$A',
      );
      expect(
        () => decompressor.decompress(compressed, maxDepth: 0),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Exceeded maximum recursion depth'),
        )),
      );
    });
  });
}
