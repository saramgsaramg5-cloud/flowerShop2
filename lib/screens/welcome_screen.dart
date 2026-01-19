import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../widgets/custom_button.dart';

/// WelcomeScreen
///هي أول شاشة تظهر للمستخدم عند فتح التطبيق
///توجيه المستخدم
///تسجيل الدخول
///إنشاء حساب جديد

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        /// Stack → يسمح بوضع عناصر خلفية حرة
        children: [
          // Background Gradient (Subtle)
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryLight
                    .withValues(alpha: 0.2), // More visible soft blob
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryLight.withValues(alpha: 0.4),
                    blurRadius: 60,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            ///SafeArea → يمنع تداخل المحتوى مع النوتش أو شريط النظام
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                ///Column + Spacer → توزيع مرن يتكيف مع كل أحجام الشاشات
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 2),

                  // Logo / Hero Image Area
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(32),
                      decoration: const BoxDecoration(
                        color: AppTheme.surfaceColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.local_florist_rounded,
                        size: 80,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Welcome Text
                  Text(
                    'اكتشف زهور\nأحلامك',
                    style: AppTheme.headingStyle.copyWith(
                      fontSize: 40,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'استكشف أجمل الزهور لكل المناسبات مباشرة من هاتفك.',
                    style: AppTheme.bodyStyle.copyWith(fontSize: 18),
                  ),

                  const Spacer(flex: 3),

                  // Action Buttons
                  CustomButton(
                    text: 'تسجيل الدخول',
                    onPressed: () {
                      try {
                        context.push('/login');
                      } catch (e) {
                        debugPrint("Nav Error: $e");
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'إنشاء حساب',
                    isOutlined: true,
                    onPressed: () {
                      try {
                        context.push('/signup');
                      } catch (e) {
                        debugPrint("Nav Error: $e");
                      }
                    },
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
