import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart'; // للتنقل بين الصفحات
import '../theme.dart'; //الثيم (الألوان والخطوط الموحدة)
import '../widgets/custom_button.dart'; //  زر مخصص بتصميم موحد
import '../services/firebase_service.dart'; //لخدمة المسؤولة عن تسجيل الدخول

/// LoginScreen
///عرض نموذج إدخال (Email + Password)
///التأكد من صحة البيانات
///إرسال البيانات إلى Firebase
///عرض أخطاء بشكل واضح
///إظهار حالة تحميل أثناء تسجيل الدخول
///

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key}); // Constructor

  @override
  //ربط الصفحة
  //State الخاص بها
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>(); // لتحقق من صحة النموذج كامل
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  //يتم استدعاؤه عند إغلاق الصفحة
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// دالة تسجيل الدخول
  Future<void> _handleLogin() async {
    //دالة غير متزامنة تتصل بالفاير بيز
    // لإغلاق الكيبورد عند الضغط على زر لوق ان
    FocusManager.instance.primaryFocus?.unfocus();

    ///التحقق من صحة البيانات
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        ///استدعاء Firebase
        ///نأخذ البيانات من الحقول  تم نرسلها إلى الفايربيز
        ///Provider يوصلنا
        ///الي FirebaseService
        await context.read<FirebaseService>().signIn(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      }

      ///لتعامل مع الأخطاء
      catch (e) {
        if (mounted) {
          ///عرض رسالة خطأ
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppTheme.errorColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }

      ///إغلاق حالة التحميل
      finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ///بناء الواجهة (UI)
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        ///الشريط العلوي --- شريط شفاف بدون ظل
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          ///زر رجوع للصفحة السابقة
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black87),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        ///يمنع تداخل المحتوى مع النوتش
        child: SingleChildScrollView(
          ///يسمح بالتمرير عند صغر الشاشة
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Form(
            key: _formKey,

            ///  نربط النموذج بالمفتاح للتحقق
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  ///العناوين
                  'اهلا بك !',
                  style: AppTheme.headingStyle,
                ),
                const SizedBox(height: 12),
                Text(
                  ///وصف
                  'يرجى إدخال بياناتك لتسجيل الدخول.',
                  style: AppTheme.bodyStyle,
                ),
                const SizedBox(height: 48),

                // Email
                TextFormField(
                  controller: _emailController,

                  ///مربوط controller
                  decoration: const InputDecoration(
                    hintText: 'البريد الإلكتروني',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال البريد الإلكتروني';
                    }
                    if (!value.contains('@')) {
                      return 'يرجى إدخال بريد إلكتروني صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Password
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    hintText: 'كلمة المرور',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال كلمة المرور';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // Login Button
                CustomButton(
                  text: 'تسجيل الدخول',
                  onPressed: _handleLogin,
                  isLoading: _isLoading,
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("ليس لديك حساب؟ ", style: AppTheme.bodyStyle),
                    GestureDetector(
                      onTap: () => context.pushReplacement('/signup'),
                      child: Text(
                        'إنشاء حساب',
                        style: AppTheme.buttonTextStyle.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
