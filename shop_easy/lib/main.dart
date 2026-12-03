import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/features/auth/screens/login_screen.dart';

import 'core/theme/app_theme.dart';
import 'features/product/providers/product_provider.dart';
import 'features/product/services/product_api_service.dart';
import 'features/product/screens/product_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShopEasyApp());
}

class ShopEasyApp extends StatelessWidget {
  const ShopEasyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductProvider(ProductApiService())..loadProducts(),
      child: MaterialApp(
        title: 'ShopEasy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const DangNhap(),
      ),
    );
  }
}
