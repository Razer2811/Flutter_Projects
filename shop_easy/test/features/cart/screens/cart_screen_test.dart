import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ValueKey;
import 'package:shop_easy/features/cart/screens/cart_screen.dart';

void main() {
  const product = CartItem(
    id: 1,
    name: 'Sản phẩm thử nghiệm',
    unitPrice: 300000,
    imageUrl: 'https://example.com/product.png',
  );

  testWidgets('updates subtotal and waives delivery at 500,000 VND', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: CartScreen(items: [product])),
    );

    expect(find.text('330.000 đ'), findsOneWidget);
    expect(find.text('30.000 đ'), findsOneWidget);

    await tester.tap(find.byTooltip('Tăng số lượng ${product.name}'));
    await tester.pumpAndSettle();

    expect(find.text('Miễn phí'), findsOneWidget);
    expect(find.text('600.000 đ'), findsNWidgets(2));
  });

  testWidgets('swipe removal can be undone and quantity zero empties cart', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: CartScreen(items: [product])),
    );

    await tester.drag(
      find.byKey(const ValueKey<int>(1)),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Giỏ hàng đang trống'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(find.text(product.name), findsOneWidget);

    await tester.tap(find.byTooltip('Giảm số lượng ${product.name}'));
    await tester.pumpAndSettle();

    expect(find.text('Giỏ hàng đang trống'), findsOneWidget);
    expect(find.text('Tiếp tục mua sắm'), findsOneWidget);
  });
}
