import 'package:flutter/material.dart';

import '../features/featured_product/featured_product_page.dart'
    deferred as featured_product;
import '../widgets/featured_product_banner.dart';
import 'login_screen.dart' deferred as login_screen;

/// Public introduction to the platform. No account is needed to view it.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  bool _opening = false;

  Future<void> _openPage({required bool signIn}) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      if (signIn) {
        await login_screen.loadLibrary();
      } else {
        await featured_product.loadLibrary();
      }
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => signIn
            ? login_screen.LoginScreen()
            : featured_product.FeaturedProductPage(),
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Could not open the page. Please try again.'),
      ));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF10304F);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F9FF),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: ink,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.water_drop, color: Color(0xFF1565C0)),
              SizedBox(width: 8),
              Flexible(child: Text('AZAL Water', overflow: TextOverflow.ellipsis)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: _opening ? null : () => _openPage(signIn: true),
              child: const Text('Sign in'),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF103A75), Color(0xFF007E8A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('AZAL WATER MANAGEMENT PLATFORM',
                              style: TextStyle(color: Color(0xFFB9E8EE), fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                          const SizedBox(height: 18),
                          const Text('Smarter water management, all in one place.',
                              style: TextStyle(color: Colors.white, fontSize: 32, height: 1.15, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 16),
                          const Text(
                            'AZAL helps water well operators manage subscribers, meter readings, consumption and finances, with reports to support everyday decisions.',
                            style: TextStyle(color: Colors.white, fontSize: 16, height: 1.6),
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: _opening ? null : () => _openPage(signIn: true),
                            icon: const Icon(Icons.login),
                            label: const Text('Sign in to the platform'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: ink,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    const Text('Built for water well operations',
                        style: TextStyle(color: ink, fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    const Text('Bring essential operational and financial information together in one digital platform.',
                        style: TextStyle(color: Color(0xFF5B7186), fontSize: 16, height: 1.5)),
                    const SizedBox(height: 22),
                    LayoutBuilder(builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 800 ? 3 : constraints.maxWidth >= 520 ? 2 : 1;
                      final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: _features.map((feature) => SizedBox(
                          width: width,
                          child: _FeatureCard(feature: feature),
                        )).toList(),
                      );
                    }),
                    const SizedBox(height: 40),
                    const Text('Featured product',
                        style: TextStyle(color: ink, fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    const Text('Discover the AZAL presentation for Web Summit Qatar 2027.',
                        style: TextStyle(color: Color(0xFF5B7186), fontSize: 16, height: 1.5)),
                    const SizedBox(height: 16),
                    FeaturedProductBanner(onTap: _opening ? null : () => _openPage(signIn: false)),
                    const SizedBox(height: 36),
                    const Center(child: Text('AZAL Water Management Platform · Azal Soft – Yemen',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF5B7186)))),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature {
  const _Feature(this.icon, this.title, this.description);
  final IconData icon;
  final String title;
  final String description;
}

const _features = <_Feature>[
  _Feature(Icons.water_drop_outlined, 'Water well management', 'Manage water wells and their operations.'),
  _Feature(Icons.people_outline, 'Subscriber management', 'Register and manage water subscribers.'),
  _Feature(Icons.speed_outlined, 'Meter readings & consumption', 'Record readings and track water consumption.'),
  _Feature(Icons.account_balance_wallet_outlined, 'Financial management', 'Track revenues, collections and expenses.'),
  _Feature(Icons.bar_chart, 'Reports & analytics', 'Generate financial and operational reports.'),
  _Feature(Icons.psychology_outlined, 'AI integration', 'Support more efficient water management with AI technologies.'),
];

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});
  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3ECF7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(feature.icon, color: const Color(0xFF1565C0), size: 28),
          const SizedBox(height: 16),
          Text(feature.title, style: const TextStyle(color: Color(0xFF10304F), fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(feature.description, style: const TextStyle(color: Color(0xFF5B7186), height: 1.5)),
        ],
      ),
    );
  }
}
