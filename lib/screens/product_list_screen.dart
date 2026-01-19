import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../theme.dart';
import '../widgets/product_card.dart';

/// ProductListScreen
/// صفحة تعرض شبكة (Grid) من المنتجات
/// تستخدم لعرض "Flowers" أو "Gifts" عند الضغط على الكروت في الصفحة الرئيسية
class ProductListScreen extends StatelessWidget {
  final String category; // 'Flowers' or 'Gifts'

  const ProductListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    // جلب المنتجات حسب القسم
    final productService = context.watch<ProductService>();
    final List<Product> products =
        category == 'Flowers' ? productService.flowers : productService.gifts;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            category == 'Flowers'
                ? 'الزهور'
                : (category == 'Gifts' ? 'الهدايا' : category),
            style: AppTheme.headingStyle.copyWith(fontSize: 24)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: products.isEmpty
            ? Center(
                child: Text(
                  'لا توجد منتجات في هذا القسم.',
                  style: AppTheme.bodyStyle,
                ),
              )
            : GridView.builder(
                itemCount: products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // عمودين
                  childAspectRatio: 0.75, // نسبة العرض للارتفاع
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  return ProductCard(
                    product: products[index],
                    onTap: () {
                      // الانتقال لصفحة التفاصيل
                      // نستخدم extra لتمرير كائن المنتج بالكامل
                      // يجب تعريف هذا المسار في GoRouter
                      context.push('/product-details', extra: products[index]);
                    },
                  );
                },
              ),
      ),
    );
  }
}
