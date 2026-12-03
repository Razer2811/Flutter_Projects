import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_api_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._apiService);

  final ProductApiService _apiService;

  List<Product> _products = const [];
  List<String> _categories = const [];
  bool _isLoading = false;
  String? _errorMessage;
  int _requestNumber = 0;

  List<Product> get products => _products;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProducts({String? query, String? category}) async {
    final requestNumber = ++_requestNumber;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetchedProducts = await _apiService.fetchProducts(
        query: query,
        category: category,
      );
      if (requestNumber != _requestNumber) return;

      final hasSearchAndCategory =
          query != null && query.trim().isNotEmpty && category != null;
      _products = hasSearchAndCategory
          ? fetchedProducts
                .where((product) => product.category == category)
                .toList(growable: false)
          : fetchedProducts;
      if ((query == null || query.trim().isEmpty) && category == null) {
        _categories =
            fetchedProducts.map((product) => product.category).toSet().toList()
              ..sort();
      }
    } on ProductApiException catch (error) {
      if (requestNumber != _requestNumber) return;
      _errorMessage = error.message;
    } on FormatException catch (error) {
      if (requestNumber != _requestNumber) return;
      _errorMessage = error.message;
    } finally {
      if (requestNumber == _requestNumber) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
}
