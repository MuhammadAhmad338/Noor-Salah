import 'package:flutter/foundation.dart';

// Temporarily disabled for iOS compatibility
// import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsService {
  AdsService._();
  static final instance = AdsService._();

  bool ready = false;

  static String get bannerUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    }
    return 'ca-app-pub-3940256099942544/6300978111';
  }

  Future<void> init() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    try {
      // Temporarily disabled for iOS compatibility
      // await MobileAds.instance.initialize();
      ready = false; // Ads disabled for now
      debugPrint('AdMob temporarily disabled for iOS compatibility');
    } catch (error, stack) {
      debugPrint('AdMob init skipped: $error\n$stack');
    }
  }
}
