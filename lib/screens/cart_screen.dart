import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'package:firebase_auth/firebase_auth.dart';     // Import Auth
import '../providers/cart_provider.dart';
import 'order_success_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  var _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final cartItems = cart.items.values.toList();
    final productIds = cart.items.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Giỏ hàng của bạn"),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(15),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Tổng cộng", style: TextStyle(fontSize: 20)),
                  const Spacer(),
                  Chip(
                    label: Text(
                      '\$${cart.totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  // Nút thanh toán
                  TextButton(
                    onPressed: (cart.totalAmount <= 0 || _isLoading)
                        ? null
                        : () async {
                      setState(() {
                        _isLoading = true;
                      });

                      try {
                        final user = FirebaseAuth.instance.currentUser;

                        // Bước 8: Lưu vào Cloud Firestore
                        await FirebaseFirestore.instance
                            .collection('orders')
                            .add({
                          'amount': cart.totalAmount,
                          'dateTime': DateTime.now().toIso8601String(),
                          'userEmail': user?.email ?? 'Guest',
                          'products': cart.items.values.map((cp) {
                            return {
                              'id': cp.product.id,
                              'title': cp.product.title,
                              'quantity': cp.quantity,
                              'price': cp.product.price,
                            };
                          }).toList(),
                        });

                        cart.clearCart();

                        if (mounted) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (ctx) => const OrderSuccessScreen(),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Lỗi: $e")),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
                    },
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text("THANH TOÁN"),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // (Giữ nguyên phần ListView bên dưới như cũ)
          Expanded(
            child: ListView.builder(
              itemCount: cart.items.length,
              itemBuilder: (ctx, i) => Dismissible(
                key: ValueKey(productIds[i]),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                  child: const Icon(Icons.delete, color: Colors.white, size: 40),
                ),
                onDismissed: (direction) {
                  cart.removeItem(productIds[i]);
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(cartItems[i].product.image),
                      ),
                      title: Text(cartItems[i].product.title),
                      subtitle: Text(
                          'Tổng: \$${(cartItems[i].product.price * cartItems[i].quantity).toStringAsFixed(2)}'),
                      trailing: Text('${cartItems[i].quantity} x'),
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}