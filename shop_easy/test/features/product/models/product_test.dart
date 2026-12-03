import 'package:flutter_test/flutter_test.dart';
import 'package:shop_easy/features/product/models/product.dart';

void main() {
  test(
    'parses API numeric fields and uses thumbnail when images are empty',
    () {
      final product = Product.fromJson({
        'id': 12,
        'title': 'Phone',
        'description': 'A test product',
        'category': 'smartphones',
        'price': 99,
        'rating': 4.5,
        'reviews': [{}, {}],
        'images': [],
        'thumbnail': 'https://example.com/phone.png',
      });

      expect(product.id, 12);
      expect(product.price, 99.0);
      expect(product.rating, 4.5);
      expect(product.reviewCount, 2);
      expect(product.thumbnail, 'https://example.com/phone.png');
    },
  );

  test('rejects a product missing required API fields', () {
    expect(
      () => Product.fromJson({'id': 1, 'title': 'Phone'}),
      throwsFormatException,
    );
  });
}
