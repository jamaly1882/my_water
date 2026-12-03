// ============================================================
// featured_product_page.dart
// شاشة "المنتج المميز" — Featured Product · Web Summit Qatar 2027
//
// تعرض بطاقة AZAL Water Management Platform كما قُدِّمت في
// Web Summit Qatar 2027: نبذة، الميزات، الرؤية، الأثر، والرابط الرسمي.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/open_link.dart';
import '../../widgets/my_app_bar.dart';

// ============================================================
// ألوان الشاشة
// ============================================================

const Color _pageBackground = Color(0xFFF5F9FF);
const Color _textDark = Color(0xFF10304F);
const Color _textMuted = Color(0xFF5B7186);
const Color _border = Color(0xFFE3ECF7);
const Color _brandBlue = Color(0xFF1565C0);
const Color _gold = Color(0xFFFFD54F);

// ============================================================
// الرابط الرسمي للمنتج
// ============================================================

const String kFeaturedProductWebsite =
    'https://azalsoftplatform.web.app/';

// ============================================================
// ميزات المنصة
// ============================================================

class _Feature {
  final IconData icon;
  final String title;
  final String description;

  const _Feature({
    required this.icon,
    required this.title,
    required this.description,
  });
}

const List<_Feature> _features = <_Feature>[
  _Feature(
    icon: Icons.water_drop,
    title: 'Water Well Management',
    description: 'Manage water wells and their operations.',
  ),
  _Feature(
    icon: Icons.people,
    title: 'Customer Management',
    description: 'Register and manage water subscribers.',
  ),
  _Feature(
    icon: Icons.water,
    title: 'Water Consumption Monitoring',
    description: 'Track customer water consumption.',
  ),
  _Feature(
    icon: Icons.speed,
    title: 'Digital Meter Readings',
    description:
        'Record meter readings and calculate consumption.',
  ),
  _Feature(
    icon: Icons.account_balance_wallet,
    title: 'Financial Management',
    description:
        'Track revenues, collections, and expenses.',
  ),
  _Feature(
    icon: Icons.bar_chart,
    title: 'Reports & Analytics',
    description:
        'Generate financial and operational reports.',
  ),
  _Feature(
    icon: Icons.psychology,
    title: 'AI Integration',
    description:
        'Support smarter and more efficient water management '
        'through AI technologies.',
  ),
];

// ============================================================
// الصفحة
// ============================================================

class FeaturedProductPage extends StatelessWidget {
  const FeaturedProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    // المحتوى إنجليزي، فتُضبط الاتجاهات من اليسار لليمين.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _pageBackground,
        appBar: const MyAppBar(
          title: 'Featured Product',
          showBackButton: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildHero(),
                    const SizedBox(height: 18),
                    _buildAbout(),
                    const SizedBox(height: 18),
                    _buildFeatures(),
                    const SizedBox(height: 18),
                    _buildVisionAndImpact(),
                    const SizedBox(height: 18),
                    _buildWebsite(context),
                    const SizedBox(height: 18),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // الترويسة
  // ----------------------------------------------------------

  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: _gold,
                  size: 32,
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
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Web Summit Qatar 2027',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'AZAL Water Management Platform',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Our Single Featured Product at Web Summit Qatar 2027',
            style: TextStyle(
              color: Color(0xFFBBDEFB),
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // نبذة عن المنصة
  // ----------------------------------------------------------

  Widget _buildAbout() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const <Widget>[
          _SectionTitle(
            icon: Icons.info_outline,
            title: 'About the Platform',
          ),
          SizedBox(height: 10),
          Text(
            'The AZAL Water Management Platform is a digital '
            'solution developed by Azal Soft – Yemen to improve '
            'water resource management through digital '
            'technologies and Artificial Intelligence (AI).',
            style: _bodyStyle,
          ),
          SizedBox(height: 10),
          Text(
            'The platform helps water well operators manage '
            'their operations efficiently by providing '
            'integrated tools for customer management, water '
            'consumption monitoring, digital meter readings, '
            'revenue and collection tracking, expense '
            'management, and comprehensive financial and '
            'operational reporting.',
            style: _bodyStyle,
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // الميزات
  // ----------------------------------------------------------

  Widget _buildFeatures() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle(
          icon: Icons.star_outline,
          title: 'Key Features',
        ),
        const SizedBox(height: 10),
        _responsiveWrap(
          _features
              .map((_Feature feature) => _featureCard(feature))
              .toList(),
        ),
      ],
    );
  }

  Widget _featureCard(_Feature feature) {
    return _card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _brandBlue.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              feature.icon,
              color: _brandBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  feature.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  feature.description,
                  style: _bodyStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // الرؤية والأثر
  // ----------------------------------------------------------

  Widget _buildVisionAndImpact() {
    return _responsiveWrap(
      <Widget>[
        _card(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _SectionTitle(
                icon: Icons.lightbulb_outline,
                title: 'Our Vision',
              ),
              SizedBox(height: 10),
              Text(
                'To contribute to sustainable water resource '
                'management by empowering water well operators '
                'and communities with digital tools and '
                'innovative technologies.',
                style: _bodyStyle,
              ),
            ],
          ),
        ),
        _card(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _SectionTitle(
                icon: Icons.public,
                title: 'Our Impact',
              ),
              SizedBox(height: 10),
              Text(
                'Designed to address water management '
                'challenges in Yemen and other water-stressed '
                'regions, with the potential to support more '
                'transparent, efficient, and sustainable water '
                'services.',
                style: _bodyStyle,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // الموقع الرسمي
  // ----------------------------------------------------------

  Widget _buildWebsite(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _SectionTitle(
            icon: Icons.language,
            title: 'Official Product Website',
          ),
          const SizedBox(height: 10),
          const SelectableText(
            kFeaturedProductWebsite,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: _brandBlue,
              decoration: TextDecoration.underline,
              decorationColor: _brandBlue,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => _openWebsite(context),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Open website'),
              ),
              OutlinedButton.icon(
                onPressed: () => _copyWebsite(context),
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copy link'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// يفتح الموقع في تبويب جديد على الويب، وعلى الجوال ينسخ الرابط.
  Future<void> _openWebsite(BuildContext context) async {
    final bool opened = openUrlPlatform(kFeaturedProductWebsite);

    if (opened) return;

    await _copyWebsite(context);
  }

  Future<void> _copyWebsite(BuildContext context) async {
    await Clipboard.setData(
      const ClipboardData(text: kFeaturedProductWebsite),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            'Link copied: $kFeaturedProductWebsite',
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // التذييل
  // ----------------------------------------------------------

  Widget _buildFooter() {
    return const Column(
      children: <Widget>[
        Text(
          'Developed by Azal Soft – Yemen',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: _textDark,
          ),
        ),
        SizedBox(height: 6),
        Text(
          "Officially selected as Azal Soft's single featured "
          'product for Web Summit Qatar 2027.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            height: 1.4,
            color: _textMuted,
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // أدوات مساعدة للبناء
  // ----------------------------------------------------------

  /// بطاقة بيضاء موحّدة لأقسام الصفحة.
  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  /// عمود واحد على الشاشات الضيقة، وعمودان على العريضة.
  Widget _responsiveWrap(List<Widget> items) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double available = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 560;

        final bool twoColumns = available >= 560;

        final double itemWidth = twoColumns
            ? (available - 12) / 2
            : available;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items
              .map(
                (Widget item) => SizedBox(
                  width: itemWidth,
                  child: item,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

// ============================================================
// عنوان القسم
// ============================================================

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: _brandBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// نمط النص الأساسي
// ============================================================

const TextStyle _bodyStyle = TextStyle(
  fontSize: 13,
  height: 1.55,
  color: _textMuted,
);
