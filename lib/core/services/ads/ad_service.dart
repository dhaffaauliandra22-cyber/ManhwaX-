abstract interface class AdService {
  Future<void> initialize();
  Future<void> preloadInterstitial();
  Future<bool> showInterstitialIfEligible();
  Future<void> dispose();
}
