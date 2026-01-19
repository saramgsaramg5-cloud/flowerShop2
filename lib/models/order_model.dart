import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final DateTime timestamp;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.timestamp,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  // Create from Firestore Document
  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    var itemsList = <CartItem>[];
    if (map['items'] != null) {
      itemsList = (map['items'] as List)
          .map((itemMap) => CartItem.fromMap(itemMap))
          .toList();
    } else {
      // Backward compatibility for old single-product orders
      // If 'items' is null, try to read old single product fields
      try {
        if (map['productId'] != null) {
          final singleItem = CartItem.fromMap(map);
          itemsList.add(singleItem);
        }
      } catch (e) {
        // Ignore conversion errors
      }
    }

    // Handle missing financial fields for old orders
    double subVal = (map['subtotal'] ?? 0).toDouble();
    double delVal = (map['deliveryFee'] ?? 0).toDouble();
    double totVal = (map['total'] ?? 0).toDouble();

    // If total is 0 but we have items (old order), roughly calculate
    if (totVal == 0 && itemsList.isNotEmpty) {
      // Old orders didn't have total stored, so we just use the first item price approx
      // or leave it as 0. Let's try to sum it up if possible or just accept 0.
      // For better UX let's recalculate if 0
      for (var item in itemsList) {
        totVal += item.totalPrice;
      }
      subVal = totVal;
    }

    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      items: itemsList,
      subtotal: subVal,
      deliveryFee: delVal,
      total: totVal,
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }
}
