import 'package:flutter/material.dart';

// Temporarily disabled for iOS compatibility
// import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../data/ads_service.dart';
import '../app.dart';

class AdBannerSlot extends StatefulWidget {
  const AdBannerSlot({super.key});

  @override
  State<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends State<AdBannerSlot> {
  // BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Temporarily disabled for iOS compatibility
    if (!AdsService.instance.ready) return;
    /*
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdsService.bannerUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Banner failed: $error');
        },
      ),
    );
    _ad = ad;
    await ad.load();
    */
  }

  @override
  void dispose() {
    // _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final premium = AppScope.of(context).settings.isPremium;
    if (premium || !_loaded) {
      return const SizedBox.shrink();
    }

    // Temporarily disabled for iOS compatibility
    return const SizedBox.shrink();
    /*
    return ColoredBox(
      color: AppColors.parchment,
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: _ad!.size.width.toDouble(),
          height: _ad!.size.height.toDouble(),
          child: AdWidget(ad: _ad!),
        ),
      ),
    );
    */
  }
}
