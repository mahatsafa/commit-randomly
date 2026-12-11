import 'package:fractal_compression_riddles/ascii_visualizer.dart';
import 'package:fractal_compression_riddles/fractal_compressor.dart';
import 'package:fractal_compression_riddles/koch_string.dart';
import 'package:fractal_compression_riddles/rle.dart';
import 'package:fractal_compression_riddles/riddle.dart';

void main(List<String> args) {
  final generator = KochStringGenerator();
  final rle = RleCompressor();
  final fractal = FractalCompressor();
  final decompressor = FractalDecompressor();
  final visualizer = AsciiVisualizer();

  final orders = [0, 1, 2, 3];
  for (var order in orders) {
    final koch = generator.generate(order: order);
    print('Koch curve order $order:');
    print(koch);

    print('\nASCII Visualizer Preview:');
    print(visualizer.render(koch));

    final compressed = rle.compress(koch);
    print('RLE compressed:');
    print(compressed);

    final decompressed = rle.decompress(compressed);
    print('RLE decompressed:');
    print(decompressed);

    print(decompressed == koch
        ? '✅ Decompression matches original.\n'
        : '❌ Decompression mismatch!\n');

    // Fractal compression experiment
    final fractalCompressed = fractal.compress(koch);
    print('Fractal compressed:');
    print(fractalCompressed);

    final fractalDecompressed = decompressor.decompress(fractalCompressed);
    print('Fractal decompressed:');
    print(fractalDecompressed);

    print(fractalDecompressed == koch
        ? '✅ Fractal decompression matches original.\n'
        : '❌ Fractal decompression mismatch!\n');
  }

  print('--- Hidden Riddle Experiment ---');
  final riddle = FractalRiddle.defaultRiddle;
  print('Original Riddle Payload:');
  print(riddle.packPayload());

  final compressedRiddle = riddle.compress();
  print('\nCompressed Riddle Rules & Root:');
  print(compressedRiddle);

  print('\nRevealing Riddle via Lossless Decompression...');
  try {
    final revealed = FractalRiddle.reveal(compressedRiddle);
    print('SUCCESS! Riddle Unlocked:\n$revealed');
  } catch (e) {
    print('FAILED to reveal riddle: $e');
  }

  print('\nRevealing Riddle as ASCII Fractal Artwork...');
  try {
    final artwork = FractalRiddle.revealAsArtwork(compressedRiddle);
    print('SUCCESS! Riddle Visual Canvas:\n$artwork');
  } catch (e) {
    print('FAILED to render riddle artwork: $e');
  }
}
