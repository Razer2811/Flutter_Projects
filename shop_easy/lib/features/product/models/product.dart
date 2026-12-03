class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.images,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int reviewCount;
  final List<String> images;

  String get thumbnail => images.isEmpty ? '' : images.first;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawTitle = json['title'];
    final rawPrice = json['price'];
    if (rawId is! num || rawTitle is! String || rawPrice is! num) {
      throw const FormatException('Thiếu thông tin bắt buộc của sản phẩm.');
    }

    final rawImages = json['images'];
    final images = rawImages is List
        ? rawImages
              .whereType<String>()
              .where((image) => image.isNotEmpty)
              .toList()
        : <String>[];
    final rawThumbnail = json['thumbnail'];
    if (images.isEmpty && rawThumbnail is String && rawThumbnail.isNotEmpty) {
      images.add(rawThumbnail);
    }

    final rawRating = json['rating'];
    final rawReviews = json['reviews'];
    return Product(
      id: rawId.toInt(),
      title: rawTitle,
      description: json['description'] is String
          ? json['description'] as String
          : '',
      category: json['category'] is String ? json['category'] as String : '',
      price: rawPrice.toDouble(),
      rating: rawRating is num ? rawRating.toDouble() : 0,
      reviewCount: rawReviews is List ? rawReviews.length : 0,
      images: List<String>.unmodifiable(images),
    );
  }
}
