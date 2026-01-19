import 'product.dart';

/// ===================================================
/// كلاس CartItem
/// يمثل عنصراً واحداً داخل سلة التسوق.
///
/// سؤال: لماذا لم نستخدم كلاس Product مباشرة في السلة؟
/// الجواب:
/// لأن عنصر السلة يحتوي على بيانات إضافية خاصة بعملية الشراء فقط، وليست جزءاً من المنتج الأصلي:
/// 1. الكمية (quantity): قابلة للتغيير.
/// 2. صورة الكرت المختار (selectedCardImage).
/// 3. الملاحظة المرفقة (note).
/// لذلك أنشأنا هذا الكلاس ليدمج "المنتج" مع "خيارات المستخدم".
/// ===================================================
class CartItem {
  final Product product; // المنتج الأصلي (لا يتغير)
  int quantity; // الكمية (قابلة للتغيير عند الزيادة/النقصان)
  String? selectedCardImage; // مسار صورة الكرت (اختياري)
  String? note; // رسالة المستخدم (اختياري)

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedCardImage,
    this.note,
  });

  // Getter لحساب المجموع لهذا العنصر تلقائياً
  // (السعر * الكمية)
  double get totalPrice => product.price * quantity;

  // تحويل الكائن إلى Map
  // لماذا؟ لأن Firestore (قاعدة البيانات) تتعامل مع صيغة JSON/Map
  // ولا تفهم كائنات Dart مباشرة.
  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.name,
      'productPrice': product.price,
      'productImage': product.imageUrl,
      'productCategory': product.category,
      'quantity': quantity,
      'selectedCardImage': selectedCardImage ?? '',
      'note': note ?? '',
    };
  }

  // إنشاء كائن من Map
  // لماذا؟ لاسترجاع البيانات من Firestore وتحويلها لكائنات
  // يمكن استخدامها داخل التطبيق.
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product(
        id: map['productId'] ?? '',
        name: map['productName'] ?? '',
        price: (map['productPrice'] ?? 0).toDouble(),
        imageUrl: map['productImage'] ?? '',
        category: map['productCategory'] ?? '',
        description: '', // Not strictly required for cart/order history
      ),
      quantity: map['quantity'] ?? 1,
      selectedCardImage: map['selectedCardImage'],
      note: map['note'],
    );
  }
}
