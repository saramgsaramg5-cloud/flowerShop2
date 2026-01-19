import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; //للتعامل مع قاعدة بيانات Firestore.
import 'package:firebase_auth/firebase_auth.dart'; //لتعامل مع المستخدمين والمصادقة

/// ===================================================
/// كلاس FavoritesService
/// مسؤول عن إدارة قائمة المفضلة للمستخدم.
///
/// لماذا ChangeNotifier؟
/// - ليسمح لأي زر مفضلة (في أي مكان بالتطبيق) أن يتحديث تلقائياً
/// - إذا قام المستخدم بإلغاء إعجاب بمنتج من صفحة التفاصيل، يجب أن يختفي القلب الأحمر من الصفحة الرئيسية فوراً.
/// ===================================================
class FavoritesService extends ChangeNotifier {
//_firestore: للوصول إلى Firestore
//_auth: للوصول إلى المستخدم الحالي.
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Set of favorite product IDs
  //_favoriteIds: مجموعة (Set) تحتوي على معرفات المنتجات المفضلة
  final Set<String> _favoriteIds = {};

  Set<String> get favoriteIds =>
      _favoriteIds; //يتيح للصفحات الحصول على المفضلة الحالية دون تعديلها مباشرة

  FavoritesService() {
    _init();
  }

  void _init() {
    // يراقب حالة تسجيل الدخول
    //إذا دخل المستخدم، يجلب المفضلة
    //إذا خرج، يتم مسح المفضلة وإرسال إشعار للواجهات
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _fetchFavorites(user.uid);
      } else {
        _favoriteIds.clear();
        notifyListeners();
      }
    });
  }

  /// جلب المفضلة من Firestore
  ///
  /// كيف تخزن المفضلة؟
  /// نخزنها كمصفوفة (Array) من الـ IDs داخل مستند المستخدم في مجموعة users.
  /// هذا يوفر تكلفة القراءة مقارنة بإنشاء collection فرعية لكل مستخدم إذا كان العدد بسيطاً.
  Future<void> _fetchFavorites(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data()!.containsKey('favorites')) {
        final List<dynamic> favs = doc.data()!['favorites'];
        _favoriteIds.clear();
        _favoriteIds.addAll(favs.cast<String>());
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching favorites: $e');
    }
  }

  //سهل على الواجهة معرفة حالة أي منتج
  bool isFavorite(String productId) {
    return _favoriteIds.contains(productId);
  }

  /// تبديل حالة المفضلة (إضافة/حذف)
  ///
  /// نستخدم استراتيجية Optimistic UI Update:
  /// 1. نحدث الواجهة فوراً (نضيف/نحذف محلياً وننبه الواجهات).
  /// 2. ثم نرسل الطلب للسيرفر في الخلفية.
  ///
  /// لماذا؟
  /// لكي يشعر المستخدم بسرعة استجابة لحظية ولا ينتظر تحميل الشبكة لمجرد وضع قلب على منتج.
  Future<void> toggleFavorite(String productId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }

    // Optimistic UI update
    notifyListeners();

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'favorites': _favoriteIds.toList(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating favorites: $e');
    }
  }
}
