class KochStringGenerator {
  /// Generates the Koch curve fractal as a string pattern.
  ///
  /// [order] is the recursion depth.
  /// [step] is the character used for a straight segment.
  /// Returns a string representing the fractal pattern.
  String generate({int order = 0, String step = '-'}) {
    if (order < 0) {
      throw ArgumentError('Order must be >= 0');
    }
    return _koch(order, step);
  }

  String _koch(int order, String step) {
    if (order == 0) {
      return step;
    }
    // Koch curve: F -> F+F--F+F
    // We use '-' as 'F', '+' as turn right, '--' as turn left
    // For string, we'll use '-', '+', to keep things ASCII and clear
    final seg = _koch(order - 1, step);
    return seg + '+' + seg + '--' + seg + '+' + seg;
  }
}
