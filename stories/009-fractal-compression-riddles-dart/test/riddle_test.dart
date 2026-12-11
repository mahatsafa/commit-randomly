import 'package:fractal_compression_riddles/fractal_compressor.dart';
import 'package:fractal_compression_riddles/riddle.dart';
import 'package:test/test.dart';

void main() {
  group('FractalRiddle', () {
    test('compresses and reveals riddle losslessly', () {
      final riddle = FractalRiddle.defaultRiddle;
      final compressed = riddle.compress();

      final revealed = FractalRiddle.reveal(compressed);
      expect(revealed, contains('QUESTION: I speak without a mouth'));
      expect(revealed, contains('ANSWER: An echo'));
    });

    test('reveals riddle directly as ASCII fractal artwork', () {
      final riddle = FractalRiddle.defaultRiddle;
      final compressed = riddle.compress();

      final artwork = FractalRiddle.revealAsArtwork(compressed);
      expect(artwork, isNotEmpty);
      expect(artwork, contains('QUESTION'));
      expect(artwork, contains('echo'));
    });

    test('throws FormatException when compressed payload is tampered', () {
      final riddle = FractalRiddle.defaultRiddle;
      final compressed = riddle.compress();

      final tampered = FractalCompressed(
        rules: compressed.rules,
        root: compressed.root.replaceFirst(':::', ':::BAD'),
      );

      expect(
        () => FractalRiddle.reveal(tampered),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Integrity check failed'),
        )),
      );
    });
  });
}
