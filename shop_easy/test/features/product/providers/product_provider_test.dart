import 'package:flutter_test/flutter_test.dart';
import 'package:shop_easy/features/product/models/product.dart';
import 'package:shop_easy/features/product/providers/product_provider.dart';
import 'package:shop_easy/features/product/services/product_api_service.dart';

void main() {
  test('applies the selected category to server-search results', () async {
    final provider = ProductProvider(
      _FakeProductApiService([
        _product(id: 1, category: 'smartphones'),
        _product(id: 2, category: 'laptops'),
      ]),
    );

    await provider.loadProducts(query: 'phone', category: 'smartphones');

    expect(provider.products.map((product) => product.id), [1]);
    provider.dispose();
  });
}

Product _product({required int id, required String category}) {
  return Product(
    id: id,
    title: 'Product $id',
    description: '',
    category: category,
    price: 10,
    rating: 4,
    reviewCount: 0,
    images: const [],
  );
}

class _FakeProductApiService extends ProductApiService {
  _FakeProductApiService(this.products);

  final List<Product> products;

  @override
  Future<List<Product>> fetchProducts({String? query, String? category}) async {
    return products;
  }
}
