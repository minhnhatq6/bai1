import 'package:flutter/material.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Hoàn tất")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 100),
            const SizedBox(height: 20),
            const Text(
              "Đặt hàng thành công!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text("Cảm ơn bạn đã mua sắm."),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // Quay về màn hình chính (xóa hết các màn hình trước đó khỏi stack)
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text("Tiếp tục mua sắm"),
            )
          ],
        ),
      ),
    );
  }
}