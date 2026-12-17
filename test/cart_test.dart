import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_search_history/models/cart.dart';

void main() {
  late Cart cart;

  setUp(() {
    cart = Cart();
  });

  test('додає один елемент за замовчуванням', () {
    cart.add('book');
    expect(cart.count, 1);
  });

  test('додає задану кількість і підсумовує різні елементи', () {
    cart.add('book', 2);
    cart.add('pen', 3);
    expect(cart.count, 5);
  });

  test('повторне додавання того самого id збільшує кількість', () {
    cart.add('book', 2);
    cart.add('book', 4);
    expect(cart.count, 6);
  });

  test('видаляє елемент із кошика', () {
    cart.add('book', 2);
    cart.add('pen', 3);
    cart.remove('book');
    expect(cart.count, 3);
  });

  test('відхиляє нульову або від’ємну кількість', () {
    expect(() => cart.add('book', 0), throwsArgumentError);
    expect(() => cart.add('pen', -1), throwsArgumentError);
    expect(cart.count, 0);
  });
}
