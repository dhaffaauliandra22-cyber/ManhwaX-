import 'ad_service.dart';

final class NoopAdService implements AdService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> preloadInterstitial() async {}

  @override
  Future<bool> showInterstitialIfEligible() async => false;

  @override
  Future<void> dispose() async {}
}
