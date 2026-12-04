// ============================================================
// featured_product_banner.dart
// بانر «المنتج المميز» — Web Summit Qatar 2027
//
// يظهر في شاشة تسجيل الدخول **قبل** الدخول، حتى يراه الزائر
// دون أن يمتلك حسابًا. البانر عرض فقط (لا يعرف شيئًا عن
// التنقل) — المستدعي يمرّر onTap الذي يفتح FeaturedProductPage.
// هذا يُبقي شاشة الدخول خفيفة: لا يستورد البانر صفحة المنتج.
// ============================================================

import 'package:flutter/material.dart';

/// بانر عرض المشاركة في Web Summit Qatar 2027.
///
/// يُستخدم خارج تسجيل الدخول (في LoginScreen) ليكون العرض
/// مرئيًا قبل الدخول، كما هو متاح أيضًا داخل HomeScreen.
class FeaturedProductBanner extends StatelessWidget {
  /// يُستدعى عند الضغط على البانر أو زر العرض.
  final VoidCallback? onTap;

  const FeaturedProductBanner({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // المحتوى إنجليزي كما في صفحة المنتج، فالاتجاه LTR.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[
                  Color(0xFF0D47A1),
                  Color(0xFF1976D2),
                  Color(0xFF00838F),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF0D47A1).withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emoji_events,
                        color: Color(0xFFFFD54F),
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'FEATURED PRODUCT',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Web Summit Qatar 2027',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'AZAL Water Management Platform',
                            style: TextStyle(
                              color: Color(0xFFBBDEFB),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.visibility_outlined, size: 19),
                    label: const Text(
                      'View Featured Product',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD54F),
                      foregroundColor: const Color(0xFF4E3400),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
