import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../services/favorites_service.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import '../models/product.dart';
import '../theme.dart';

/// FavoritesScreen
/// تعرض قائمة المنتجات التي أضافها المستخدم للمفضلة
/// تعتمد على FavoritesService للحصول على المعرفات
/// ثم تستخدم ProductService لجلب تفاصيل المنتج
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. مراقبة خدمة المفضلة للحصول على قائمة المعرفات (IDs)
    final favoritesService = context.watch<FavoritesService>();
    final favoriteIds = favoritesService.favoriteIds;

    // 2. مراقبة خدمة المنتجات لتحويل المعرفات إلى كائنات منتجات كاملة
    final productService = context.watch<ProductService>();

    // 3. تحويل (Map) المعرفات إلى قائمة منتجات
    final List<Product> favoriteProducts = favoriteIds
        .map((id) => productService.getProductById(id))
        .whereType<Product>() // تصفية العناصر الفارغة (null) إن وجدت
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المفضلة'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTheme.headingStyle.copyWith(fontSize: 24),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppTheme.primaryColor),
          onPressed: () => context.pop(),
        ),
      ),
      // إذا كانت القائمة فارغة نعرض رسالة مناسبة
      body: favoriteProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border,
                      size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'لا يوجد مفضلة بعد',
                    style:
                        AppTheme.subheadingStyle.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            )
          // عرض المنتجات في شبكة (Grid)
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75, // نسبة العرض للارتفاع لتناسب كرت المنتج
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: favoriteProducts.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  product: favoriteProducts[index],
                  onTap: () {
                    // الانتقال لصفحة التفاصيل عند الضغط
                    context.push('/product-details',
                        extra: favoriteProducts[index]);
                  },
                );
              },
            ),
    );
  }
}
