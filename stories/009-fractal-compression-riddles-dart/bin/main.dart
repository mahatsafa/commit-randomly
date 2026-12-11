import 'package:fractal_compression_riddles/koch_string.dart';

void main(List<String> args) {
  final generator = KochStringGenerator();

  final orders = [0, 1, 2, 3];
  for (var order in orders) {
    print('Koch curve order $order:');
    print(generator.generate(order: order));
    print('');
  }
}
