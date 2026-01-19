import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';
import '../models/order_model.dart';
import '../theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/quantity_selector.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartService>();
    final items = cart.items;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('السلة', style: AppTheme.headingStyle),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon:
                  const Icon(Icons.delete_outline, color: AppTheme.errorColor),
              onPressed: () {
                // Confirm clear
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('إفراغ السلة'),
                    content: const Text('هل أنت متأكد من حذف جميع العناصر؟'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('إلغاء'),
                      ),
                      TextButton(
                        onPressed: () {
                          cart.clearCart();
                          Navigator.pop(ctx);
                        },
                        child: const Text('حذف',
                            style: TextStyle(color: AppTheme.errorColor)),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'السلة فارغة',
                    style:
                        AppTheme.subheadingStyle.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 200,
                    child: CustomButton(
                      text: 'تسوق الآن',
                      onPressed: () => context.go('/home'),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // List of Items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                item.product.imageUrl,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: AppTheme.subheadingStyle
                                        .copyWith(fontSize: 16),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${item.product.price.toStringAsFixed(2)}',
                                    style: AppTheme.bodyStyle.copyWith(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  // Show Note/Card badge if present
                                  if (item.note != null &&
                                          item.note!.isNotEmpty ||
                                      item.selectedCardImage != null &&
                                          item.selectedCardImage!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Row(
                                        children: [
                                          if (item.selectedCardImage != null &&
                                              item.selectedCardImage!
                                                  .isNotEmpty)
                                            const Padding(
                                              padding: EdgeInsets.only(left: 4),
                                              child: Icon(Icons.card_giftcard,
                                                  size: 14, color: Colors.grey),
                                            ),
                                          if (item.note != null &&
                                              item.note!.isNotEmpty)
                                            const Padding(
                                              padding: EdgeInsets.only(left: 4),
                                              child: Icon(Icons.edit_note,
                                                  size: 16, color: Colors.grey),
                                            ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Quantity
                            Column(
                              children: [
                                QuantitySelector(
                                  quantity: item.quantity,
                                  size: 28,
                                  onIncrement: () {
                                    cart.updateQuantity(
                                        item, item.quantity + 1);
                                  },
                                  onDecrement: () {
                                    cart.updateQuantity(
                                        item, item.quantity - 1);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close,
                                      size: 18, color: Colors.grey),
                                  onPressed: () {
                                    cart.removeFromCart(item);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Invoice Section
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(30)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRow('المجموع الفرعي', cart.subtotal),
                      const SizedBox(height: 8),
                      _buildRow('رسوم التوصيل', cart.deliveryFee),
                      const Divider(height: 24),
                      _buildRow('الإجمالي', cart.total, isTotal: true),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'تأكيد الطلب',
                        onPressed: () => _confirmOrder(context, cart),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTheme.headingStyle.copyWith(fontSize: 18)
              : AppTheme.bodyStyle.copyWith(color: Colors.grey[600]),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: isTotal
              ? AppTheme.headingStyle
                  .copyWith(fontSize: 20, color: AppTheme.primaryColor)
              : AppTheme.bodyStyle
                  .copyWith(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }

  Future<void> _confirmOrder(BuildContext context, CartService cart) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تسجيل الدخول لإتمام الطلب')),
      );
      // context.push('/login'); // Optional: redirect to login
      return;
    }

    try {
      // Create Order
      final order = OrderModel(
        id: const Uuid().v4(),
        userId: user.uid,
        items: List.from(cart.items), // Deep copy items logic if needed
        subtotal: cart.subtotal,
        deliveryFee: cart.deliveryFee,
        total: cart.total,
        timestamp: DateTime.now(),
      );

      // Save to Firebase
      await context.read<OrderService>().placeOrder(order);

      // Clear Cart
      cart.clearCart();

      if (context.mounted) {
        // Show Success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم استلام طلبك بنجاح!'),
            backgroundColor: AppTheme.primaryColor,
          ),
        );

        // Replace all routes with Home then push MyOrders or go directly
        // Better UX: Go to MyOrders to see the new order
        context.go('/my-orders');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }
}
