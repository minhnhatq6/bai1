import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import './providers/cart_provider.dart';
import './screens/product_list_screen.dart';
import './screens/auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        // ĐÃ SỬA LẠI CHÍNH XÁC: chữ 'x' viết thường
          apiKey: "AIzaSyCp6abKuc4-bXvswuDcSEgZckdzjCiocbM",
          authDomain: "test-6fa9d.firebaseapp.com",
          projectId: "test-6fa9d",
          storageBucket: "test-6fa9d.firebasestorage.app",
          messagingSenderId: "955347870237",
          appId: "1:955347870237:web:96bc1fbfb2e7c8e46a5cf4",
          measurementId: "G-KWC12B24W1"
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Bán hàng Online',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: StreamBuilder(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (ctx, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (userSnapshot.hasData) {
              return const ProductListScreen();
            }
            return const AuthScreen();
          },
        ),
      ),
    );
  }
}