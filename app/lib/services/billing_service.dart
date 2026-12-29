import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config/billing_config.dart';

class BillingActionResult {
  const BillingActionResult({
    required this.unlocked,
    required this.message,
  });

  final bool unlocked;
  final String message;
}

/// Handles Google Play one-time Lifetime Billing via RevenueCat.
///
/// While [BillingConfig.revenueCatAndroidApiKey] is empty (or running on Web
/// preview), this service operates in safe **Preview Mode** so you can test
/// the full paywall flow without touching Google Play or spending real money.
class BillingService {
  bool _configured = false;
  String? _livePrice;

  bool get isLiveConfigured =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      BillingConfig.isRevenueCatConfigured &&
      _configured;

  String get displayLifetimePrice =>
      _livePrice ?? BillingConfig.fallbackLifetimePrice;

  Future<bool> initialize() async {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        !BillingConfig.isRevenueCatConfigured) {
      return false;
    }

    try {
      await Purchases.setLogLevel(LogLevel.warn);
      final config =
          PurchasesConfiguration(BillingConfig.revenueCatAndroidApiKey);
      await Purchases.configure(config);
      _configured = true;

      final offerings = await Purchases.getOfferings();
      final lifetimePackage = _findLifetimePackage(offerings);
      if (lifetimePackage != null) {
        _livePrice = lifetimePackage.storeProduct.priceString;
      }

      final info = await Purchases.getCustomerInfo();
      return _hasActiveEntitlement(info);
    } catch (e) {
      debugPrint('Billing init skipped: $e');
      return false;
    }
  }

  Future<BillingActionResult> purchaseLifetime() async {
    if (!isLiveConfigured) {
      return const BillingActionResult(
        unlocked: true,
        message: 'Preview Mode: Lifetime unlocked locally (no charge).',
      );
    }

    try {
      final offerings = await Purchases.getOfferings();
      final pkg = _findLifetimePackage(offerings);
      if (pkg == null) {
        return const BillingActionResult(
          unlocked: false,
          message:
              'Lifetime product is not ready in Google Play Console yet. Please try again later.',
        );
      }
      final result = await Purchases.purchase(PurchaseParams.package(pkg));
      final active = _hasActiveEntitlement(result.customerInfo);
      return BillingActionResult(
        unlocked: active,
        message: active
            ? 'Thank you! Lifetime access is unlocked.'
            : 'Purchase finished, but access is not active yet.',
      );
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return const BillingActionResult(
          unlocked: false,
          message: 'Purchase cancelled.',
        );
      }
      return BillingActionResult(
        unlocked: false,
        message: e.message ?? 'Could not complete purchase. Please try again.',
      );
    } catch (e) {
      return BillingActionResult(
        unlocked: false,
        message: 'Could not complete purchase: $e',
      );
    }
  }

  Future<BillingActionResult> restorePurchases() async {
    if (!isLiveConfigured) {
      return const BillingActionResult(
        unlocked: false,
        message:
            'Preview Mode: Connect your RevenueCat & Google Play key to restore real purchases.',
      );
    }

    try {
      final info = await Purchases.restorePurchases();
      final active = _hasActiveEntitlement(info);
      return BillingActionResult(
        unlocked: active,
        message: active
            ? 'Your lifetime purchase has been restored!'
            : 'No previous lifetime purchase found for this Google account.',
      );
    } catch (e) {
      return BillingActionResult(
        unlocked: false,
        message: 'Could not restore purchases: $e',
      );
    }
  }

  Package? _findLifetimePackage(Offerings offerings) {
    final current = offerings.current;
    if (current == null) return null;
    if (current.lifetime != null) return current.lifetime;
    for (final pkg in current.availablePackages) {
      if (pkg.storeProduct.identifier == BillingConfig.lifetimeProductId) {
        return pkg;
      }
    }
    return null;
  }

  bool _hasActiveEntitlement(CustomerInfo info) {
    return info.entitlements.active.containsKey(BillingConfig.entitlementId);
  }
}
