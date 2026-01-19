import 'package:flutter/material.dart';
import '../theme.dart';

/// SectionHeader
/// عنوان للأقسام (Our Latest, Best Sellers, etc.)
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll; // اختياري في حال أردنا زر "مشاهدة الكل"

  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTheme.headingStyle.copyWith(fontSize: 24),
          ),
          // إذا تم تمرير دالة onSeeAll نظهر الزر
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: Text(
                'عرض الكل',
                style: AppTheme.bodyStyle.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
