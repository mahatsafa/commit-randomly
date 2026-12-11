import 'ascii_visualizer.dart';
import 'fractal_compressor.dart';

/// Encapsulates a riddle that can be encoded into a fractal payload,
/// compressed via [FractalCompressor], and revealed losslessly via [FractalDecompressor].
class FractalRiddle {
  final String question;
  final String answer;

  const FractalRiddle({
    required this.question,
    required this.answer,
  });

  /// Standard sample riddle.
  static const defaultRiddle = FractalRiddle(
    question: 'I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?',
    answer: 'An echo',
  );

  /// Packs riddle into a payload string formatted with recursive markers and repetitive padding.
  String packPayload() {
    const header = ':::FRACTAL_RIDDLE_HEADER:::';
    const footer = ':::FRACTAL_RIDDLE_FOOTER:::';
    return '$header\nQUESTION: $question\nANSWER: $answer\n$footer';
  }

  /// Encodes and compresses this riddle into a [FractalCompressed] object.
  FractalCompressed compress() {
    final compressor = FractalCompressor();
    return compressor.compress(packPayload());
  }

  /// Attempts to reveal the riddle solution from [compressed].
  /// Throws [FormatException] if decompression fails or payload integrity is violated.
  static String reveal(FractalCompressed compressed) {
    final decompressor = FractalDecompressor();
    final decompressed = decompressor.decompress(compressed);

    const header = ':::FRACTAL_RIDDLE_HEADER:::';
    const footer = ':::FRACTAL_RIDDLE_FOOTER:::';

    if (!decompressed.startsWith(header) || !decompressed.endsWith(footer)) {
      throw FormatException('Integrity check failed: corrupted or lossy decompression.');
    }

    return decompressed;
  }

  /// Reveals the decompressed riddle rendered directly as ASCII fractal artwork.
  ///
  /// Decompresses [compressed] and plots the payload onto an ASCII grid using
  /// [AsciiVisualizer].
  static String revealAsArtwork(
    FractalCompressed compressed, {
    int turnStep = 1,
    String strokeChar = '',
  }) {
    final decompressed = reveal(compressed);
    final sanitized = decompressed.replaceAll('\r\n', ' ').replaceAll('\n', ' ');
    final visualizer = AsciiVisualizer();
    return visualizer.render(
      sanitized,
      turnStep: turnStep,
      strokeChar: strokeChar,
    );
  }
}
