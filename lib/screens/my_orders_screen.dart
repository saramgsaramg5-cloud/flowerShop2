import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../services/order_service.dart';
import '../models/order_model.dart';
import '../theme.dart';

/// MyOrdersScreen
/// صفحة تعرض سجل طلبات المستخدم
/// تقوم بجلب البيانات من OrderService
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // مراقبة خدمة الطلبات لجلب القائمة وحالة التحميل
    // سؤال: لماذا استخدمنا context.watch هنا؟
    // الجواب: لأننا نريد إعادة بناء (Rebuild) الشاشة بالكامل عندما تتغير قائمة الطلبات أو حالة التحميل.
    // بمجرد ما يتم استدعاء notifyListeners() في OrderService، سيتم تشغيل هذا الكود مرة أخرى.
    final orderService = context.watch<OrderService>();
    final orders = orderService.orders;
    final isLoading = orderService.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTheme.headingStyle.copyWith(fontSize: 24),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppTheme.primaryColor),
          onPressed: () => context.go('/'),
        ),
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator()) // عرض مؤشر التحميل عند الانتظار
          : orders.isEmpty
              // حالة القائمة الفارغة (Empty State)
              // مهمة لتحسين تجربة المستخدم بدلاً من عرض شاشة بيضاء فارغة
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_bag_outlined,
                          size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'لا يوجد طلبات بعد',
                        style: AppTheme.subheadingStyle
                            .copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              // عرض قائمة الطلبات
              // سؤال: لماذا ListView.builder؟
              // الجواب: لأن عدد الطلبات قد يكون كبيراً.
              // الـ builder يقوم ببناء العناصر الظاهرة على الشاشة فقط (Lazy Loading)، مما يحسن الأداء ويوفر الذاكرة.
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _buildOrderCard(context, order);
                  },
                ),
    );
  }

  /// بناء كرت الطلب الواحد
  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header: Date and Order ID
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMM dd, yyyy').format(order.timestamp),
                style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '#${order.id.substring(0, 6)}',
                style: AppTheme.bodyStyle.copyWith(color: Colors.grey),
              ),
            ],
          ),
          const Divider(height: 24),

          // 2. Items List
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            item.product.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: AppTheme.subheadingStyle
                                    .copyWith(fontSize: 16),
                              ),
                              Text(
                                '${item.quantity} x \$${item.product.price}',
                                style: AppTheme.bodyStyle.copyWith(
                                    color: Colors.grey[700], fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${item.totalPrice.toStringAsFixed(2)}',
                          style: AppTheme.bodyStyle.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor),
                        ),
                      ],
                    ),
                    // Item Note/Card
                    if ((item.selectedCardImage != null &&
                            item.selectedCardImage!.isNotEmpty) ||
                        (item.note != null && item.note!.isNotEmpty))
                      Padding(
                        padding: const EdgeInsets.only(top: 8, right: 72),
                        child: Row(
                          children: [
                            if (item.selectedCardImage != null &&
                                item.selectedCardImage!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Image.asset(
                                    item.selectedCardImage!,
                                    width: 30,
                                    height: 30,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            if (item.note != null && item.note!.isNotEmpty)
                              Expanded(
                                child: Text(
                                  item.note!,
                                  style: AppTheme.bodyStyle.copyWith(
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.grey[600]),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              )),

          const Divider(),

          // 3. Totals
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('المجموع',
                  style: AppTheme.headingStyle.copyWith(fontSize: 16)),
              Text('\$${order.total.toStringAsFixed(2)}',
                  style: AppTheme.headingStyle
                      .copyWith(fontSize: 18, color: AppTheme.primaryColor)),
            ],
          ),
        ],
      ),
    );
  }
}
