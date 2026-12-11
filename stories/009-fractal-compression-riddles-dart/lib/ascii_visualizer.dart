import 'dart:math';

/// Minimal ASCII-art renderer for turtle-like fractal string patterns.
class AsciiVisualizer {
  /// 8-way directional vectors for grid turtle graphics.
  static const List<Point<int>> _directions = [
    Point(1, 0),   // 0: East
    Point(1, 1),   // 1: South-East
    Point(0, 1),   // 2: South
    Point(-1, 1),  // 3: South-West
    Point(-1, 0),  // 4: West
    Point(-1, -1), // 5: North-West
    Point(0, -1),  // 6: North
    Point(1, -1),  // 7: North-East
  ];

  static const List<String> _dirChars = [
    '-',  // East
    '\\', // South-East
    '|',  // South
    '/',  // South-West
    '-',  // West
    '\\', // North-West
    '|',  // North
    '/',  // North-East
  ];

  /// Renders [pattern] into a 2D ASCII grid string.
  ///
  /// Recognized symbols:
  /// - `+`: turn right by [turnStep] directions (default 1 = 45°)
  /// - `--`: turn left by 2 * [turnStep] directions
  /// - `-` or other printable characters: draw segment in current direction
  String render(
    String pattern, {
    int turnStep = 1,
    int initialDir = 0,
    String strokeChar = '',
  }) {
    if (pattern.isEmpty) return '';

    final canvas = <Point<int>, String>{};
    var current = const Point(0, 0);
    var dir = initialDir % 8;
    if (dir < 0) dir += 8;

    int minX = 0, maxX = 0, minY = 0, maxY = 0;

    void plot(Point<int> p, String char) {
      canvas[p] = char;
      if (p.x < minX) minX = p.x;
      if (p.x > maxX) maxX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.y > maxY) maxY = p.y;
    }

    var i = 0;
    while (i < pattern.length) {
      final char = pattern[i];

      if (char == '+') {
        dir = (dir + turnStep) % 8;
        i++;
      } else if (char == '-') {
        if (i + 1 < pattern.length && pattern[i + 1] == '-') {
          // Double minus: turn left
          dir = (dir - turnStep * 2) % 8;
          if (dir < 0) dir += 8;
          i += 2;
        } else {
          // Single minus: draw forward segment
          final drawChar = strokeChar.isNotEmpty ? strokeChar : _dirChars[dir];
          plot(current, drawChar);
          final vec = _directions[dir];
          current = Point(current.x + vec.x, current.y + vec.y);
          i++;
        }
      } else if (char == ' ') {
        final vec = _directions[dir];
        current = Point(current.x + vec.x, current.y + vec.y);
        i++;
      } else {
        final drawChar = strokeChar.isNotEmpty ? strokeChar : char;
        plot(current, drawChar);
        final vec = _directions[dir];
        current = Point(current.x + vec.x, current.y + vec.y);
        i++;
      }
    }

    final width = maxX - minX + 1;
    final height = maxY - minY + 1;

    final lines = List.generate(
      height,
      (_) => List.filled(width, ' '),
    );

    for (final entry in canvas.entries) {
      final x = entry.key.x - minX;
      final y = entry.key.y - minY;
      lines[y][x] = entry.value;
    }

    return lines.map((l) => l.join('')).join('\n');
  }
}
