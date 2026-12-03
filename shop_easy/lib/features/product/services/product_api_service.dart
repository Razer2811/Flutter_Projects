import 'package:dio/dio.dart';

import '../models/product.dart';

class ProductApiService {
  ProductApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://dummyjson.com',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  Future<List<Product>> fetchProducts({String? query, String? category}) async {
    final normalizedQuery = query?.trim() ?? '';
    final path = normalizedQuery.isNotEmpty
        ? '/products/search'
        : category != null
        ? '/products/category/${Uri.encodeComponent(category)}'
        : '/products';
    final queryParameters = <String, dynamic>{'limit': 0};
    if (normalizedQuery.isNotEmpty) {
      queryParameters['q'] = normalizedQuery;
    }

    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data;
      if (data is! Map) {
        throw const FormatException('Phản hồi API không đúng định dạng.');
      }

      final rawProducts = data['products'];
      if (rawProducts is! List) {
        throw const FormatException(
          'Phản hồi API không có danh sách sản phẩm.',
        );
      }

      return rawProducts
          .map((item) {
            if (item is! Map) {
              throw const FormatException(
                'Dữ liệu sản phẩm không đúng định dạng.',
              );
            }
            return Product.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false);
    } on DioException catch (error) {
      throw ProductApiException(_messageFor(error));
    }
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Kết nối đến máy chủ quá thời gian. Vui lòng thử lại.';
      case DioExceptionType.connectionError:
        return 'Không thể kết nối đến máy chủ. Hãy kiểm tra mạng của bạn.';
      case DioExceptionType.badResponse:
        return 'Máy chủ trả về lỗi ${error.response?.statusCode ?? ''}.';
      case DioExceptionType.cancel:
        return 'Yêu cầu tải sản phẩm đã bị hủy.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return 'Không thể tải sản phẩm. Vui lòng thử lại sau.';
    }
  }
}

class ProductApiException implements Exception {
  const ProductApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
