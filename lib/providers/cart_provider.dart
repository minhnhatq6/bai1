import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartProvider with ChangeNotifier {
  // Map để lưu sản phẩm: key là ID sản phẩm
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  // Thêm vào giỏ hàng
  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      // Nếu đã có thì tăng số lượng
      _items.update(
        product.id,
            (existingCartItem) => CartItem(
          product: existingCartItem.product,
          quantity: existingCartItem.quantity + 1,
        ),
      );
    } else {
      // Nếu chưa có thì thêm mới
      _items.putIfAbsent(
        product.id,
            () => CartItem(product: product),
      );
    }
    notifyListeners();
  }

  // Giảm số lượng hoặc xóa
  void removeSingleItem(int productId) {
    if (!_items.containsKey(productId)) {
      return;
    }
    if (_items[productId]!.quantity > 1) {
      _items.update(
          productId,
              (existingCartItem) => CartItem(
              product: existingCartItem.product,
              quantity: existingCartItem.quantity - 1));
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  // Xóa hẳn sản phẩm khỏi giỏ
  void removeItem(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Xóa sạch giỏ hàng (sau khi thanh toán)
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}