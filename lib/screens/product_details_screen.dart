import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models/product.dart';
import '../services/favorites_service.dart';
import '../services/cart_service.dart';
import '../theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/quantity_selector.dart';

/// ProductDetailsScreen
/// صفحة تفاصيل المنتج
/// تعرض: الصورة، السعر، الاسم، الوصف
/// تتيح: اختيار كرت، كتابة ملاحظة، الإضافة للمفضلة
class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  // للتحكم في الصورة المختارة للكرت المرفق
  int _selectedCardIndex = -1;
  int _quantity = 1;
  final TextEditingController _noteController = TextEditingController();

  // Mock list of cards (assets)
  final List<String> _cards = [
    'assets/card1.jpeg',
    'assets/card2.jpeg',
    'assets/card3.jpeg',
    'assets/card4.jpeg',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // مراقبة حالة المفضلة
    // مراقبة حالة المفضلة
    final isFav = context.select<FavoritesService, bool>(
      (service) => service.isFavorite(widget.product.id),
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 1. صورة المنتج (SliverAppBar)
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                backgroundColor: AppTheme.backgroundColor,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'product-${widget.product.id}',
                    child: Image.asset(
                      widget.product.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                actions: [
                  IconButton(
                    icon: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? AppTheme.errorColor : Colors.grey,
                      ),
                    ),
                    onPressed: () {
                      context
                          .read<FavoritesService>()
                          .toggleFavorite(widget.product.id);

                      // Show Toast
                      if (!isFav) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تمت الإضافة للمفضلة'),
                            backgroundColor: AppTheme.primaryColor,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 16),
                ],
              ),

              // 2. المحتوى
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  transform:
                      Matrix4.translationValues(0, -20, 0), // Overlap effect
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // خط صغير للديكور
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // الاسم والسعر
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.product.name,
                                style: AppTheme.headingStyle,
                              ),
                            ),
                            Text(
                              '\$${widget.product.price.toStringAsFixed(2)}',
                              style: AppTheme.headingStyle.copyWith(
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Quantity Selector
                        Row(
                          children: [
                            Text(
                              'الكمية',
                              style: AppTheme.subheadingStyle,
                            ),
                            const Spacer(),
                            QuantitySelector(
                              quantity: _quantity,
                              onIncrement: () => setState(() => _quantity++),
                              onDecrement: () => setState(() {
                                if (_quantity > 1) _quantity--;
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // الوصف
                        Text(
                          'الوصف',
                          style: AppTheme.subheadingStyle,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.product.description,
                          style: AppTheme.bodyStyle,
                        ),
                        const SizedBox(height: 32),

                        // اختيار كرت
                        Text(
                          'اختر بطاقة إهداء (اختياري)',
                          style: AppTheme.subheadingStyle,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _cards.length,
                            itemBuilder: (context, index) {
                              final isSelected = _selectedCardIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCardIndex =
                                        isSelected ? -1 : index; // Toggle
                                  });
                                },
                                child: Container(
                                  width: 80,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    border: isSelected
                                        ? Border.all(
                                            color: AppTheme.primaryColor,
                                            width: 3)
                                        : null,
                                    borderRadius: BorderRadius.circular(12),
                                    image: DecorationImage(
                                      image: AssetImage(_cards[index]),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Center(
                                          child: Icon(Icons.check_circle,
                                              color: AppTheme.primaryColor,
                                              size: 30),
                                        )
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 32),

                        // كتابة ملاحظة
                        Text(
                          'أضف ملاحظة',
                          style: AppTheme.subheadingStyle,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _noteController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'أكتب رسالتك هنا...',
                          ),
                        ),
                        const SizedBox(
                            height: 150), // مسافة للزر العائم + مساحة إضافية
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // زر الإضافة للسلة (عائم في الأسفل)
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: CustomButton(
              text:
                  'إضافة للسلة - \$${(widget.product.price * _quantity).toStringAsFixed(2)}',
              onPressed: () {
                final selectedCard = _selectedCardIndex != -1
                    ? _cards[_selectedCardIndex]
                    : null;

                context.read<CartService>().addToCart(
                      widget.product,
                      _quantity,
                      selectedCard: selectedCard,
                      note: _noteController.text.trim(),
                    );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تمت الإضافة للسلة'),
                    backgroundColor: AppTheme.primaryColor,
                    duration: Duration(seconds: 1),
                  ),
                );

                context.pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
