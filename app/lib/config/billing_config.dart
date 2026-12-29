/// Configuration for Google Play one-time Lifetime Billing via RevenueCat.
///
/// Replace [revenueCatAndroidApiKey] with your real `goog_...` public SDK key
/// from RevenueCat before uploading to Google Play Store.
/// While empty, the app runs safely in Preview / Sandbox Demo Mode so you can
/// test every screen without spending any money.
class BillingConfig {
  static const String revenueCatAndroidApiKey = '';
  static const String entitlementId = 'pro';
  static const String lifetimeProductId = 'lifetime_access';

  /// Displayed only in Preview Mode before Google Play returns your live ₹ price.
  static const String fallbackLifetimePrice = '₹199';

  /// Live legal links hosted on Vercel (required by Google Play & RevenueCat).
  static const String privacyPolicyUrl =
      'https://bill-reminder-site-prasad-da86.vercel.app/privacy.html';
  static const String termsOfUseUrl =
      'https://bill-reminder-site-prasad-da86.vercel.app/terms.html';

  static bool get isRevenueCatConfigured =>
      revenueCatAndroidApiKey.trim().isNotEmpty;
}
