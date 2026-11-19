import 'package:flutter/material.dart';

import '../core/app_palette.dart';
import '../core/theme.dart';
import '../data/settings_store.dart';

class OverviewScreen extends StatefulWidget {
  final bool isOnboarding;

  const OverviewScreen({super.key, this.isOnboarding = true});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OverviewItem> _items = [
    OverviewItem(
      icon: Icons.access_time,
      title: 'Prayer Times',
      description:
          'Accurate prayer times based on your location. Never miss a prayer with timely notifications.',
      color: AppColors.emerald,
    ),
    OverviewItem(
      icon: Icons.explore,
      title: 'Qibla Direction',
      description:
          'Find the direction to Mecca with our precise compass. Perfect for travel and new locations.',
      color: AppColors.gold,
    ),
    OverviewItem(
      icon: Icons.menu_book,
      title: 'Daily Duas',
      description:
          'A collection of beautiful duas for different occasions. Strengthen your connection with Allah.',
      color: AppColors.sage,
    ),
    OverviewItem(
      icon: Icons.nights_stay,
      title: 'Peace & Calm',
      description:
          'Designed with serenity in mind. A distraction-free experience for your spiritual journey.',
      color: AppColors.pine,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _nextPage() async {
    if (_currentPage < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else if (widget.isOnboarding) {
      // Mark onboarding as completed
      final store = SettingsStore();
      await store.setOnboardingCompleted(true);
      // Navigate to main app
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/main');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button (only show during onboarding)
            if (widget.isOnboarding)
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: TextButton(
                    onPressed: () async {
                      final store = SettingsStore();
                      await store.setOnboardingCompleted(true);
                      if (mounted) {
                        Navigator.of(context).pushReplacementNamed('/main');
                      }
                    },
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontFamily: AppTheme.font,
                        color: context.palette.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  return _buildPage(_items[index]);
                },
              ),
            ),
            // Page indicators
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _items.length,
                  (index) => _buildIndicator(index == _currentPage),
                ),
              ),
            ),
            // Next button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => _nextPage(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _currentPage == _items.length - 1 ? 'Get Started' : 'Next',
                    style: TextStyle(
                      fontFamily: AppTheme.font,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OverviewItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon
          Container(
            width: 148,
            height: 148,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, size: 68, color: item.color),
          ),
          const SizedBox(height: 36),
          // Title
          Text(
            item.title,
            style: TextStyle(
              fontFamily: AppTheme.font,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: context.palette.ink,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Description
          Text(
            item.description,
            style: TextStyle(
              fontFamily: AppTheme.font,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: context.palette.muted,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.gold : context.palette.line,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class OverviewItem {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  OverviewItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}
