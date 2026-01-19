import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  // Calculate Subtotal (sum of item prices)
  double get subtotal =>
      _items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));

  // Delivery Fee (Fixed as per request)
  double get deliveryFee => 15.0;

  // Total (Subtotal + Delivery)
  double get total => subtotal + (items.isEmpty ? 0 : deliveryFee);

  // Total Items Count
  int get itemCount => _items.fold(0, (count, item) => count + item.quantity);

  // Add Item to Cart
  void addToCart(Product product, int quantity,
      {String? selectedCard, String? note}) {
    // Check if exactly same item configuration exists to merge
    // For simplicity, if card/note are different, treat as new item line
    // If exact match, just update quantity

    int index = _items.indexWhere((item) =>
        item.product.id == product.id &&
        item.selectedCardImage == selectedCard &&
        item.note == note);

    if (index != -1) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(
        product: product,
        quantity: quantity,
        selectedCardImage: selectedCard,
        note: note,
      ));
    }
    notifyListeners();
  }

  // Remove Item
  void removeFromCart(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  // Update Quantity
  void updateQuantity(CartItem item, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(item);
    } else {
      item.quantity = newQuantity;
      notifyListeners();
    }
  }

  // Clear Cart
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
