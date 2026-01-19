import 'package:flutter/material.dart';
import '../models/product.dart';

/// ProductService (Provider)
/// مسؤول عن:
/// 1. توفير بيانات المنتجات (Mock Data)
/// 2. إدارة المفضلة (Favorites Logic)
///
class ProductService extends ChangeNotifier {
  // --- Mock Data ---

  // قائمة بجميع المنتجات
  final List<Product> _allProducts = [
    // Flowers
    const Product(
      id: 'f1',
      name: 'باقة ورد دمشقي - روزا داماسكينا',
      price: 45.0,
      imageUrl: 'assets/flower9.jpeg',
      category: 'Flowers',
    ),
    const Product(
      id: 'f2',
      name: 'باقة ورد صغيرة برتقالية',
      price: 35.0,
      imageUrl: 'assets/flower15.jpeg',
      category: 'Flowers',
    ),
    const Product(
      id: 'f3',
      name: 'باقة من زنابق ستارغيزر مع الورود',
      price: 50.0,
      imageUrl: 'assets/flower18.jpeg',
      category: 'Flowers',
    ),
    const Product(
      id: 'f4',
      name: 'باقة من مزيج ورود الحدائق الصفراء والزهور البيضاء الرقيقة',
      price: 40.0,
      imageUrl: 'assets/flower19.jpeg',
      category: 'Flowers',
    ),
    const Product(
      id: 'f5',
      name: 'باقة من الورود الحمراء وزهور الجيبسوفيلا',
      price: 55.0,
      imageUrl: 'assets/flower20.jpeg',
      category: 'Flowers',
    ),
    const Product(
      id: 'f6',
      name: 'باقة من ورود وردية وبيضاء مع زهور التوليب والكوبية',
      price: 65.0,
      imageUrl: 'assets/flower21.jpeg',
      category: 'Flowers',
    ),
    const Product(
      id: 'f7',
      name: 'باقة من ورود حمراء مغلفة بغلاف أسود – هدية عيد ميلاد',
      price: 70.0,
      imageUrl: 'assets/flower22.jpeg',
      category: 'Flowers',
    ),
    // Gifts / Masterpieces
    const Product(
      id: 'g1',
      name: 'مزهرية عصرية أنيقة',
      price: 120.0,
      imageUrl: 'assets/masterpiece1.jpeg',
      category: 'Gifts',
    ),
    const Product(
      id: 'g2',
      name: 'مزهرية زجاجية أنيقة',
      price: 85.0,
      imageUrl: 'assets/masterpiece2.jpeg',
      category: 'Gifts',
    ),
    const Product(
      id: 'g3',
      name: 'مزهرية زجاجية طويلة أنيقة',
      price: 200.0,
      imageUrl: 'assets/masterpiece3.jpeg',
      category: 'Gifts',
    ),
    const Product(
      id: 'g4',
      name: 'مزهرية وردية أنيقة',
      price: 45.0,
      imageUrl: 'assets/masterpiece4.jpeg',
      category: 'Gifts',
    ),
    const Product(
      id: 'g5',
      name: 'مزهرية مصممة بشكل فريد مستوحاة من الطبيعة',
      price: 45.0,
      imageUrl: 'assets/masterpiece13.jpeg',
      category: 'Gifts',
    ),
    const Product(
      id: 'g6',
      name: 'مزهرية بتصميم حلزوني مميز',
      price: 45.0,
      imageUrl: 'assets/masterpiece10.jpeg',
      category: 'Gifts',
    ),
    const Product(
      id: 'g7',
      name: 'مزهرية ذات ملمس مضلع عمودي مميز ولمسة نهائية وردية غير لامعة',
      price: 45.0,
      imageUrl: 'assets/masterpiece11.jpeg',
      category: 'Gifts',
    ),


  ];

  // --- Methods ---

  /// البحث عن منتج باستخدام المعرف
  Product? getProductById(String id) {
    try {
      return _allProducts.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // --- Getters ---

  // جميع المنتجات
  List<Product> get products => _allProducts;

  // الورود فقط
  List<Product> get flowers =>
      _allProducts.where((p) => p.category == 'Flowers').toList();

  // الهدايا/التحف فقط
  List<Product> get gifts =>
      _allProducts.where((p) => p.category == 'Gifts').toList();

  // أحدث المنتجات (آخر 4 مثلاً)
  List<Product> get latestProducts => _allProducts.take(4).toList();

  // الأكثر مبيعاً (مجرد Mock نأخذ عناصر عشوائية او محددة)
  List<Product> get bestSellers => _allProducts.reversed.take(4).toList();
}
