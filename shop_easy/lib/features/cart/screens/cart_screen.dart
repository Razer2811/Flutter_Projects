import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({
    this.items = const [],
    this.onCartChanged,
    this.onContinueShopping,
    super.key,
  });

  final List<CartItem> items;
  final ValueChanged<List<CartItem>>? onCartChanged;
  final VoidCallback? onContinueShopping;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const int _freeShippingThreshold = 500000;
  static const int _deliveryFee = 30000;

  late final List<CartItem> _items;

  int get _subtotal =>
      _items.fold(0, (total, item) => total + item.unitPrice * item.quantity);

  int get _currentDeliveryFee =>
      _subtotal >= _freeShippingThreshold ? 0 : _deliveryFee;

  int get _total => _subtotal + _currentDeliveryFee;

  @override
  void initState() {
    super.initState();
    _items = List<CartItem>.of(widget.items);
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = _items.fold(0, (total, item) => total + item.quantity);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Giỏ hàng ($itemCount)'), centerTitle: true),
      body: SafeArea(
        top: false,
        child: _items.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.paddingM),
                    child: Dismissible(
                      key: ValueKey(item.id),
                      direction: DismissDirection.endToStart,
                      background: _buildDeleteBackground(),
                      secondaryBackground: _buildDeleteBackground(),
                      onDismissed: (direction) => _removeItem(item, index),
                      child: _buildCartItem(item),
                    ),
                  );
                },
              ),
      ),
      bottomNavigationBar: _items.isEmpty ? null : _buildOrderSummary(),
    );
  }

  Widget _buildCartItem(CartItem item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSizes.paddingS),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            child: SizedBox(
              width: 76,
              height: 76,
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const ColoredBox(
                  color: Color(0xFFEAF0F7),
                  child: Icon(Icons.image_outlined, color: Color(0xFF9AAEC4)),
                ),
                errorWidget: (context, url, error) => const ColoredBox(
                  color: Color(0xFFEAF0F7),
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Color(0xFF9AAEC4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                Text(
                  _formatCurrency(item.unitPrice),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingS),
                Row(
                  children: [
                    _buildQuantityButton(
                      tooltip: 'Giảm số lượng ${item.name}',
                      icon: Icons.remove,
                      onPressed: () => _changeQuantity(item, item.quantity - 1),
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _buildQuantityButton(
                      tooltip: 'Tăng số lượng ${item.name}',
                      icon: Icons.add,
                      onPressed: () => _changeQuantity(item, item.quantity + 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        icon: Icon(icon, size: 18),
        style: IconButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: AppColors.primary.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: const Icon(
        Icons.delete_outline_rounded,
        color: AppColors.surface,
        size: 28,
      ),
    );
  }

  Widget _buildOrderSummary() {
    final amountToFreeShipping = _freeShippingThreshold - _subtotal;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.paddingM,
          AppSizes.paddingM,
          AppSizes.paddingM,
          AppSizes.paddingM,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (amountToFreeShipping > 0) ...[
              Row(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Expanded(
                    child: Text(
                      'Mua thêm ${_formatCurrency(amountToFreeShipping)} để được miễn phí giao hàng',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingM),
            ],
            _buildSummaryRow('Tạm tính', _formatCurrency(_subtotal)),
            const SizedBox(height: AppSizes.paddingS),
            _buildSummaryRow(
              'Phí giao hàng',
              _currentDeliveryFee == 0
                  ? 'Miễn phí'
                  : _formatCurrency(_currentDeliveryFee),
              valueColor: _currentDeliveryFee == 0
                  ? AppColors.success
                  : AppColors.textPrimary,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.paddingM),
              child: Divider(height: 1, color: AppColors.border),
            ),
            _buildSummaryRow(
              'Tổng cộng',
              _formatCurrency(_total),
              isTotal: true,
            ),
            const SizedBox(height: AppSizes.paddingM),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _checkout,
                child: const Text('Tiến hành thanh toán'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color:
                valueColor ??
                (isTotal ? AppColors.primary : AppColors.textPrimary),
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.primary,
                size: 42,
              ),
            ),
            const SizedBox(height: AppSizes.paddingL),
            const Text(
              'Giỏ hàng đang trống',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSizes.paddingS),
            const Text(
              'Hãy khám phá và thêm sản phẩm bạn yêu thích vào giỏ hàng.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSizes.paddingL),
            ElevatedButton.icon(
              onPressed: _continueShopping,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Tiếp tục mua sắm'),
            ),
          ],
        ),
      ),
    );
  }

  void _changeQuantity(CartItem item, int quantity) {
    if (quantity <= 0) {
      final index = _items.indexWhere((cartItem) => cartItem.id == item.id);
      if (index >= 0) {
        _removeItem(item, index);
      }
      return;
    }

    setState(() {
      final index = _items.indexWhere((cartItem) => cartItem.id == item.id);
      if (index >= 0) {
        _items[index] = item.copyWith(quantity: quantity);
      }
    });
    _notifyCartChanged();
  }

  void _removeItem(CartItem item, int index) {
    setState(() => _items.removeWhere((cartItem) => cartItem.id == item.id));
    _notifyCartChanged();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã xóa ${item.name} khỏi giỏ hàng'),
          action: SnackBarAction(
            label: 'Hoàn tác',
            onPressed: () => _undoRemove(item, index),
          ),
        ),
      );
  }

  void _undoRemove(CartItem item, int index) {
    if (_items.any((cartItem) => cartItem.id == item.id)) {
      return;
    }

    setState(() {
      final insertionIndex = index.clamp(0, _items.length);
      _items.insert(insertionIndex, item);
    });
    _notifyCartChanged();
  }

  void _notifyCartChanged() {
    widget.onCartChanged?.call(List<CartItem>.unmodifiable(_items));
  }

  void _continueShopping() {
    if (widget.onContinueShopping != null) {
      widget.onContinueShopping!.call();
    } else {
      Navigator.maybePop(context);
    }
  }

  void _checkout() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chức năng thanh toán đang được phát triển'),
      ),
    );
  }

  String _formatCurrency(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return '$formatted đ';
  }
}

class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.unitPrice,
    required this.imageUrl,
    this.quantity = 1,
  });

  final int id;
  final String name;
  final int unitPrice;
  final String imageUrl;
  final int quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      name: name,
      unitPrice: unitPrice,
      imageUrl: imageUrl,
      quantity: quantity ?? this.quantity,
    );
  }
}
