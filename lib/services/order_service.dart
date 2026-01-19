import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';

/// ===================================================
/// كلاس OrderService
/// مسؤول عن إدارة طلبات المستخدم (إرسال طلب جديد، جلب الطلبات السابقة).
///
/// لماذا يرث من ChangeNotifier؟
/// - لكي نتمكن من تنبيه الواجهات (مثل شاشة طلباتي) عند تحميل بيانات جديدة أو حدوث خطأ.
/// - مثال: عندما تبدأ عملية الجلب، نغير isLoading إلى true وننبه الواجهة لتعرض مؤشر التحميل.
/// ===================================================
class OrderService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  OrderService() {
    _init();
  }

  // تهيئة الخدمة
  // نستمع لحالة المستخدم، إذا سجل الدخول نجلب طلباته، وإذا خرج نفرغ القائمة.
  void _init() {
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        fetchOrders();
      } else {
        _orders = [];
        notifyListeners(); // تنبيه الواجهة لتحديث القائمة (تصبح فارغة)
      }
    });
  }

  /// جلب الطلبات من Firestore
  /// لماذا Future؟ لأن هذه العملية تستغرق وقتاً وتعتمد على الشبكة (Asynchronous).
  Future<void> fetchOrders() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // تفعيل مؤشر التحميل وتنبيه الواجهة
    _isLoading = true;
    notifyListeners();

    try {
      final querySnapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .get();

      _orders = querySnapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      // If index is missing, it might throw. Fallback:
      try {
        final querySnapshot = await _firestore
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .get();

        _orders = querySnapshot.docs.map((doc) {
          return OrderModel.fromMap(doc.data(), doc.id);
        }).toList();
        // Sort manually in memory
        _orders.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      } catch (e2) {
        debugPrint('Error fetching orders retry: $e2');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// إنشاء طلب جديد
  /// يستقبل كائن OrderModel ويخزنه في Firestore.
  Future<void> placeOrder(OrderModel order) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // إضافة الطلب إلى مجموعة orders في قاعدة البيانات
      await _firestore.collection('orders').add(order.toMap());

      // تحديث القائمة المحلية فوراً (Client-side update)
      // بدلاً من انتظار إعادة جلب البيانات بالكامل، نضيف الطلب الجديد في البداية.
      _orders.insert(0, order);
      notifyListeners();
    } catch (e) {
      debugPrint('Error placing order: $e');
      rethrow;
    }
  }
}
