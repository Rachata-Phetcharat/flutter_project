// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:star_wars_shop/screens/cart/cart_screen.dart';

// THEME
import 'theme/app_theme.dart';

// FIREBASE OPTIONS (รัน flutterfire configure จะเขียนทับไฟล์นี้)
import 'firebase_options.dart';

// PROVIDERS
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';

// SCREENS
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/signin_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home_root.dart';
import 'screens/product/product_detail_screen.dart';
import 'screens/search/search_screen.dart';
import 'screens/favorites/favorites_screen.dart';
import 'screens/orders/order_history_screen.dart';
import 'screens/profile/profile_screen.dart';

// MODELS
import 'models/product.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const StarWarsShop());
}

class StarWarsShop extends StatelessWidget {
  const StarWarsShop({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Star Wars Shop',
        theme: buildTheme(),

        // เริ่มที่ Onboarding
        initialRoute: '/onboarding',

        // กำหนดเส้นทางหลักทั้งหมด
        routes: {
          '/onboarding': (_) => const OnboardingScreen(),
          '/signin': (_) => const SignInScreen(),
          '/signup': (_) => const SignUpScreen(),
          '/home': (_) => const HomeRoot(),

          // เนื้อหาหลัก
          '/product': (_) => const ProductDetailScreen(),
          '/search': (_) => const SearchScreen(),
          '/favorites': (_) => const FavoritesScreen(),
          '/orders': (_) => const OrderHistoryScreen(),
          '/profile': (_) => const ProfileScreen(),
          '/cart': (_) => const CartScreen(),
        },

        // กันพลาดเวลาเรียก /product โดยไม่มี arguments ที่ถูกต้อง
        onGenerateRoute: (settings) {
          if (settings.name == '/product' && settings.arguments is! Product) {
            return MaterialPageRoute(builder: (_) => const HomeRoot());
          }
          return null;
        },
      ),
    );
  }
}
