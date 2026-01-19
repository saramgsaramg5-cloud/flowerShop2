import 'package:flutter/material.dart'; // استيراد مكتبة واجهات Flutter الأساسية
import 'package:flutter_localizations/flutter_localizations.dart'; // لدعم اللغات (العربية) واتجاه الكتابة RTL
import 'package:firebase_core/firebase_core.dart'; // استيراد مكتبة Firebase الأساسية
import 'package:firebase_auth/firebase_auth.dart'; // استيراد مكتبة Firebase للتحقق من الهوية (تسجيل الدخول والخروج)
import 'package:provider/provider.dart'; // مكتبة Provider: هي الحل المختار لإدارة الحالة (State Management) لأنها سهلة، فعالة، ومدعومة من مجتمع فلاتر
import 'package:go_router/go_router.dart'; // مكتبة GoRouter: تستخدم لإدارة التنقل (Navigation) بطريقة تعريفية (Declarative) تدعم الروابط العميقة (Deep Linking)
import 'firebase_options.dart'; // ملف إعدادات Firebase

import 'theme.dart'; // استيراد مكتبة للتصميم (الألوان والخطوط)
import 'models/product.dart'; // Data Model

import 'services/firebase_service.dart'; // استيراد مكتبة Firebase للخدمات
import 'services/product_service.dart'; // استيراد خدمة المنتجات
import 'services/favorites_service.dart';
import 'services/order_service.dart';
import 'services/cart_service.dart';
import 'screens/welcome_screen.dart'; //
import 'screens/login_screen.dart'; //
import 'screens/signup_screen.dart'; //
import 'screens/profile_screen.dart'; //
import 'screens/home_screen.dart'; // الصفحة الرئيسية
import 'screens/product_details_screen.dart';
import 'screens/product_list_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/my_orders_screen.dart';
import 'screens/cart_screen.dart';
import 'widgets/scaffold_with_cart.dart';

///  تطبيق متجر الزهور
/// التطبيق مقسم الي
/// ---------------------------------
/// 1 Services (Data Layer)
/// يتعامل مع البيانات
/// الاتصال بالفاير بيز -  Firebase
/// تسجيل دخول و إنشاء حساب و جلب أو تخزين بيانات
/// أي شيء له علاقة بالفاير بيز يكون هنا
/// ---------------------------------
/// 2 Screens (Presentation Layer)
/// صفحات التطبيق الواجهات
/// هذا الجزء اللي المستخدم يشوفه ويتفاعل معاه
/// ----------------------------------
/// 3 State Management
/// إدارة حالة التطبيق
/// هل المستخدم مسجل دخول؟
/// من هو المستخدم الحالي؟

/// ===================================================
/// سؤال: لماذا استخدمنا Provider؟
/// الجواب:
/// Provider هو أداة تساعدنا "نحقن" البيانات (Dependency Injection) في شجرة التطبيق.
/// بدلاً من تمرير البيانات يدوياً من الأب إلى الابن (Prop Drilling)،
/// نضع البيانات في "مكان مركزي" في الأعلى، وأي صفحة في الأسفل تحتاج البيانات تطلبها مباشرة.
///
/// سؤال: لماذا استخدمنا ChangeNotifier؟
/// الجواب:
/// هو كلاس في Flutter يتيح لنا تنبيه الشاشات عند حدوث تغيير في البيانات.
/// عند استدعاء notifyListeners()، يقوم Provider بإعادة بناء الـ Widgets التي تستمع لهذه البيانات فقط.
/// ===================================================

void main() async {
  // نضمن أن Flutter
  // جاهز قبل تشغيل أي كود
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase
  // وربطه بالتطبيق
  //  بدون هذا السطر Firebase لن يعمل
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // تشغيل التطبيق
  runApp(const MyApp());
}

///  هنا نجهز Provider
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // MultiProvider---> يسمح لنا بتوفير أكثر من Provider
      providers: [
        // 1. Provider خاص بـ FirebaseService
        // استخدمنا Provider عادي (ليس ChangeNotifierProvider) لأن هذا الكلاس لا يحتوي على حالة متغيرة تحتاج مراقبة (Stateless Service).
        // هو فقط كلاس مساعد يحتوي دوال (Methods) للتعامل مع Firebase.
        Provider<FirebaseService>(
          create: (_) => FirebaseService(),
        ),

        // 2. Providers خاصة بالبيانات (Data & State)
        // استخدمنا ChangeNotifierProvider لأن هذه الخدمات تحتوي على بيانات متغيرة (سلة، منتجات، مفضلة).
        // ونحتاج تحديث الواجهة تلقائياً عند تغير هذه البيانات.
        ChangeNotifierProvider<ProductService>(
          create: (_) =>
              ProductService(), // خدمة المنتجات: تجلب القائمة وتحتفظ بها
        ),
        ChangeNotifierProvider<FavoritesService>(
          create: (_) =>
              FavoritesService(), // خدمة المفضلة: تدير قائمة المفضلات وتحديث الأيقونات
        ),
        ChangeNotifierProvider<OrderService>(
          create: (_) =>
              OrderService(), // خدمة الطلبات: إدارة عمليات الشراء والسجل
        ),
        ChangeNotifierProvider<CartService>(
          create: (_) =>
              CartService(), // خدمة السلة: إضافة وحذف العناصر وحساب المجموع
        ),

        // 3. StreamProvider لمراقبة حالة المستخدم
        // لماذا StreamProvider؟
        // لأن Firebase Auth يعطينا "بث مستمر" (Stream) من التغييرات في حالة المستخدم (تسجيل دخول، خروج، تغير نت).
        // الـ StreamProvider يستمع لهذا البث ويحدث الواجهة فوراً عند أي تغيير.
        StreamProvider<User?>(
          create: (context) => context.read<FirebaseService>().authStateChanges,
          initialData: null,
        ),
      ],
      // التطبيق الحقيقي يبدأ من هنا
      child: const FlowerShopApp(),
    );
  }
}

class FlowerShopApp extends StatelessWidget {
  const FlowerShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    // نراقب حالة المستخدم
    // لو null → غير مسجل
    // لو فيه قيمة → مسجل دخول
    final authUser = context.watch<User?>(); // From StreamProvider
    // نستخدم
    //GoRouter للتنقل
    // لأنه أسهل وأنظف و يدعم الروابط و يتحكم في الدخول للصفحات حسب حالة المستخدم
    final GoRouter router = GoRouter(
      initialLocation: '/', // أول صفحة تفتح
      // redirect تتحكم في السماح أو المنع من الدخول للصفحات
      redirect: (context, state) {
        // هل المستخدم في صفحات الدخول أو التسجيل؟
        final isLoggedIn = authUser != null;
        final isLoggingIn = state.uri.toString() == '/login' ||
            state.uri.toString() == '/signup';
        // هل في صفحة الترحيب؟
        final isWelcoming = state.uri.toString() == '/';

        // الحالة 1:
        // إذا المستخدم مسجل دخول
        // وحاول يدخل welcome أو login أو signup
        // يتم تحويله مباشرة إلى الصفحة الرئيسية
        if (isLoggedIn && (isLoggingIn || isWelcoming)) {
          return '/home';
        }

        // الحالة 2:
        // إذا المستخدم غير مسجل دخول
        // وحاول يدخل صفحة تتطلب تسجيل (مثل Home أو Profile)
        // نرجعه لصفحة الترحيب
        final protectedRoutes = [
          '/home',
          '/profile',
          '/product-details',
          '/cart',
          '/my-orders',
          '/favorites'
        ];
        final isGoingToProtected = protectedRoutes
                .any((route) => state.uri.toString().startsWith(route)) ||
            state.uri.toString().startsWith('/products');

        if (!isLoggedIn && isGoingToProtected) {
          return '/';
        }

        // غير ذلك → لا يوجد تحويل
        return null; // No redirection needed
      },

      routes: [
        // Public Routes (No Cart Bar)
        GoRoute(
          path: '/',
          builder: (context, state) => const WelcomeScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),

        // ShellRoute:
        // سؤال: لماذا نستخدم ShellRoute؟
        // الجواب:
        // نستخدمه عندما نريد "واجهة ثابتة" تحيط بمجموعة من الصفحات.
        // في حالتنا، نريد إظهار "شريط السلة العائم" (Floating Cart Bar) في الأسفل دائمًا
        // أثناء التنقل بين (الرئيسية، البروفايل، التفاصيل، إلخ).
        // الـ ShellRoute يقوم ببناء الـ ScaffoldWithCart مرة واحدة، ويغير المحتوى (child) بداخله فقط.
        ShellRoute(
          builder: (context, state, child) {
            return ScaffoldWithCart(child: child);
          },
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
            GoRoute(
              path: '/product-details',
              builder: (context, state) {
                // استلام الكائن المرر مع التصفح
                Product product = state.extra as Product;
                return ProductDetailsScreen(product: product);
              },
            ),
            GoRoute(
                path: '/products/:category',
                builder: (context, state) {
                  final category = state.pathParameters['category']!;
                  return ProductListScreen(category: category);
                }),
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),
            GoRoute(
              path: '/my-orders',
              builder: (context, state) => const MyOrdersScreen(),
            ),
            GoRoute(
              path: '/cart',
              builder: (context, state) => const CartScreen(),
            ),
          ],
        ),
      ],
    );

    return MaterialApp.router(
      title: 'متجر الزهور', // Translated title
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      locale: const Locale('ar', 'AE'), // Set default locale to Arabic
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'AE'), // Arabic
        Locale('en', 'US'), // English (Backup)
      ],
    );
  }
}
