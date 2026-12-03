import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/currency.dart';
import '../../cart/screens/cart_screen.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import '../../../features/auth/screens/profile_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final Set<int> _favoriteProductIds = {};
  final Map<int, CartItem> _cartItems = {};
  Timer? _searchDebounce;
  String _searchQuery = '';
  String? _selectedCategory;
  bool _showFavorites = false;

  static const Map<String, String> _categoryLabels = {
    'smartphones': 'Điện thoại',
    'laptops': 'Laptop',
    'tablets': 'Máy tính bảng',
    'mobile-accessories': 'Phụ kiện điện thoại',
    'sports-accessories': 'Phụ kiện thể thao',
    'mens-watches': 'Đồng hồ nam',
    'womens-watches': 'Đồng hồ nữ',
    'beauty': 'Làm đẹp',
    'skin-care': 'Chăm sóc da',
    'skincare': 'Chăm sóc da',
    'fragrances': 'Nước hoa',
    'groceries': 'Thực phẩm',
    'home-decoration': 'Trang trí nhà',
    'furniture': 'Nội thất',
    'tops': 'Áo',
    'womens-dresses': 'Đầm nữ',
    'womens-shoes': 'Giày nữ',
    'mens-shirts': 'Áo nam',
    'mens-shoes': 'Giày nam',
    'sunglasses': 'Kính mát',
    'automotive': 'Ô tô',
    'motorcycle': 'Xe máy',
    'lighting': 'Đèn',
  };

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<Product> _visibleProducts(List<Product> products) {
    return products
        .where(
          (product) =>
              !_showFavorites || _favoriteProductIds.contains(product.id),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final products = _visibleProducts(productProvider.products);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        titleSpacing: AppSizes.paddingM,
        title: const Row(
          children: [
            Icon(Icons.shopping_bag_outlined, size: 23),
            SizedBox(width: AppSizes.paddingS),
            Text(
              'ShopEasy',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Tìm kiếm sản phẩm',
            onPressed: _searchFocusNode.requestFocus,
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip:
                'Giỏ hàng: ${_cartItems.values.fold(0, (total, item) => total + item.quantity)} sản phẩm',
            onPressed: _openCart,
            icon: Badge(
              isLabelVisible: _cartItems.isNotEmpty,
              label: Text(
                '${_cartItems.values.fold(0, (total, item) => total + item.quantity)}',
              ),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: AppSizes.paddingS),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingM,
                  AppSizes.paddingM,
                  AppSizes.paddingM,
                  AppSizes.paddingL,
                ),
                child: _buildSearchField(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _showFavorites ? 'Sản phẩm yêu thích' : 'Sản phẩm',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${products.length} sản phẩm',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.paddingM,
                  AppSizes.paddingXS,
                  AppSizes.paddingM,
                  0,
                ),
                child: Text(
                  'Giá quy đổi demo: 1 USD = 25.000 đ',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.paddingM),
              _buildCategoryFilters(productProvider.categories),
              const SizedBox(height: AppSizes.paddingS),
              if (productProvider.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: AppSizes.paddingL * 2,
                  ),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (productProvider.errorMessage != null)
                _buildErrorState(productProvider.errorMessage!)
              else if (products.isEmpty)
                _buildEmptyState()
              else
                GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.paddingM,
                    AppSizes.paddingS,
                    AppSizes.paddingM,
                    AppSizes.paddingL,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSizes.paddingM,
                    mainAxisSpacing: AppSizes.paddingM,
                    mainAxisExtent: 276,
                  ),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final priceInVnd = convertUsdToVndForDemo(product.price);

                    return ProductCard(
                      name: product.title,
                      price: formatVnd(priceInVnd),
                      rating: product.rating.toStringAsFixed(1),
                      imageUrl: product.thumbnail,
                      isFavorite: _favoriteProductIds.contains(product.id),
                      onTap: () => _openProductDetail(product),
                      onFavoritePressed: () => _toggleFavorite(product),
                      onAddToCart: () => _addToCart(product),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      onChanged: _onSearchChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Tìm sản phẩm...',
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                tooltip: 'Xóa nội dung tìm kiếm',
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(List<String> categories) {
    final options = <String?>[null, ...categories];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSizes.paddingS),
        itemBuilder: (context, index) {
          final category = options[index];
          final isSelected = category == _selectedCategory;

          return FilterChip(
            label: Text(_categoryLabel(category)),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (selected) {
              if (selected) {
                setState(() => _selectedCategory = category);
                _loadProducts();
              }
            },
            labelStyle: TextStyle(
              color: isSelected ? AppColors.surface : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
            backgroundColor: AppColors.surface,
            selectedColor: AppColors.primary,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingS),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: AppColors.textSecondary,
            size: 44,
          ),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.paddingM),
          OutlinedButton.icon(
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(String? category) {
    if (category == null) return 'Tất cả';
    final translated = _categoryLabels[category];
    if (translated != null) return translated;

    return category
        .split('-')
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), _loadProducts);
  }

  void _loadProducts() {
    context.read<ProductProvider>().loadProducts(
      query: _searchQuery,
      category: _selectedCategory,
    );
  }

  Widget _buildEmptyState() {
    final message = _showFavorites
        ? 'Bạn chưa có sản phẩm yêu thích'
        : 'Không tìm thấy sản phẩm phù hợp';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingL,
        vertical: AppSizes.paddingL * 2,
      ),
      child: Column(
        children: [
          Icon(
            _showFavorites
                ? Icons.favorite_border_rounded
                : Icons.search_off_rounded,
            color: AppColors.textSecondary.withValues(alpha: 0.65),
            size: 48,
          ),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return NavigationBar(
      selectedIndex: _showFavorites ? 1 : 0,
      onDestinationSelected: (index) {
        if (index == 2) {
          Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (context) => const Profile()),
          );
          return;
        }

        setState(() => _showFavorites = index == 1);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront_rounded),
          label: 'Cửa hàng',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border_rounded),
          selectedIcon: Icon(Icons.favorite_rounded),
          label: 'Yêu thích',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Tài khoản',
        ),
      ],
    );
  }

  void _toggleFavorite(Product product) {
    setState(() {
      if (_favoriteProductIds.contains(product.id)) {
        _favoriteProductIds.remove(product.id);
      } else {
        _favoriteProductIds.add(product.id);
      }
    });
  }

  void _openProductDetail(Product product) {
    final priceInVnd = convertUsdToVndForDemo(product.price);
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          name: product.title,
          category: _categoryLabel(product.category),
          price: formatVnd(priceInVnd),
          rating: product.rating.toStringAsFixed(1),
          reviewCount: product.reviewCount,
          description: product.description,
          imageUrls: product.images.isEmpty ? [''] : product.images,
          isFavorite: _favoriteProductIds.contains(product.id),
          onFavoriteChanged: (isFavorite) {
            setState(() {
              if (isFavorite) {
                _favoriteProductIds.add(product.id);
              } else {
                _favoriteProductIds.remove(product.id);
              }
            });
          },
          onAddToCart: () => _addToCart(product),
        ),
      ),
    );
  }

  void _addToCart(Product product) {
    final priceInVnd = convertUsdToVndForDemo(product.price);
    setState(() {
      final currentItem = _cartItems[product.id];
      _cartItems[product.id] = currentItem == null
          ? CartItem(
              id: product.id,
              name: product.title,
              unitPrice: priceInVnd,
              imageUrl: product.thumbnail,
            )
          : currentItem.copyWith(quantity: currentItem.quantity + 1);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã thêm ${product.title} vào giỏ hàng'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openCart() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          items: List<CartItem>.of(_cartItems.values),
          onCartChanged: (items) {
            setState(() {
              _cartItems
                ..clear()
                ..addEntries(items.map((item) => MapEntry(item.id, item)));
            });
          },
          onContinueShopping: () => Navigator.pop(context),
        ),
      ),
    );
  }
}
