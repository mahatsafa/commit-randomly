import 'package:fractal_compression_riddles/ascii_visualizer.dart';
import 'package:fractal_compression_riddles/koch_string.dart';
import 'package:test/test.dart';

void main() {
  group('AsciiVisualizer', () {
    final visualizer = AsciiVisualizer();

    test('renders order 0 Koch pattern as single segment', () {
      final koch0 = KochStringGenerator().generate(order: 0);
      final rendered = visualizer.render(koch0);
      expect(rendered, equals('-'));
    });

    test('renders order 1 Koch pattern as ASCII grid', () {
      final koch1 = KochStringGenerator().generate(order: 1);
      final rendered = visualizer.render(koch1);
      expect(rendered, isNotEmpty);
      expect(rendered, contains('\\'));
    });

    test('returns empty string for empty pattern', () {
      expect(visualizer.render(''), equals(''));
    });
  });
}
