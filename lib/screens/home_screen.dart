import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/product_service.dart';
import '../theme.dart';
import '../widgets/section_header.dart';
import '../widgets/product_card.dart';
import '../widgets/category_card.dart';

/// HomeScreen
/// الصفحة الرئيسية للتطبيق
/// تحتوي على الأقسام الرئيسية والعرض العام للمنتجات
/// الهيكل العام:
/// Scaffold -> SingleChildScrollView -> Column [Header, Latest, BestSeller, Categories]
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الوصول لبيانات المنتجات
    // context.watch: يسمح للصفحة بتحديث نفسها تلقائياً أي تغيير في بيانات المنتجات (مثل تحميلها لأول مرة).
    final productService = context.watch<ProductService>();
    final latestProducts = productService.latestProducts;
    final bestSellers = productService.bestSellers;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor, // استخدام لون الخلفية من الثيم
      body: SafeArea(
        // SingleChildScrollView:
        // يستخدم لجعل الشاشة قابلة للتمرير (Infinite Scroll) إذا كان المحتوى أطول من الشاشة.
        // ضروري جداً لتجنب أخطاء "RenderFlex overflowed" في الشاشات الصغيرة.
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header (Top Bar)
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // جهة اليسار: لوقو التطبيق و اسم التطبيق
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_florist_rounded,
                            color: AppTheme.primaryColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'متجر الزهور',
                          style: AppTheme.headingStyle.copyWith(fontSize: 22),
                        ),
                      ],
                    ),

                    // جهة اليمين: أيقونة البروفايل
                    GestureDetector(
                      onTap: () {
                        // الانتقال لصفحة البروفايل
                        context.push('/profile');
                      },
                      child: const CircleAvatar(
                        radius: 20,
                        backgroundColor: AppTheme.surfaceColor,
                        backgroundImage: AssetImage(
                            'assets/person12.png'), // Mock User Image for now
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. Our Latest Section
              const SectionHeader(title: 'أحدث المنتجات'),
              SizedBox(
                height: 240, // ارتفاع القائمة الأفقية
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  itemCount: latestProducts.length,
                  itemBuilder: (context, index) {
                    return ProductCard(
                      product: latestProducts[index],
                      onTap: () {
                        context.push('/product-details',
                            extra: latestProducts[index]);
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // 3. Best Sellers Section
              const SectionHeader(title: 'الأكثر مبيعاً'),
              SizedBox(
                height: 240,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  itemCount: bestSellers.length,
                  itemBuilder: (context, index) {
                    return ProductCard(
                      product: bestSellers[index],
                      onTap: () {
                        context.push('/product-details',
                            extra: bestSellers[index]);
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // 4. Our Products Section (Categories)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'منتجاتنا',
                  style: AppTheme.headingStyle.copyWith(fontSize: 24),
                ),
              ),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    // Flowers Card
                    CategoryCard(
                      title: 'الزهور',
                      imageUrl:
                          'assets/flower8.jpeg', // Selected a nice flower image
                      onTap: () {
                        context.push('/products/Flowers');
                      },
                    ),

                    // Masterpieces / Gifts Card
                    CategoryCard(
                      title: 'الهدايا', // Or Masterpieces
                      imageUrl: 'assets/masterpiece1.jpeg',
                      onTap: () {
                        context.push('/products/Gifts');
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }
}
