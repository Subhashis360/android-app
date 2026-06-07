# billing-monetization

In-app purchases, subscriptions, ads.

## Stack

- **Cross-platform:** RevenueCat (`react-native-purchases` / `purchases-android`) — wraps Play Billing + StoreKit, entitlements, receipt validation. Strongly preferred for speed + correctness.
- **Expo:** `expo-in-app-purchases` (basic) or RevenueCat via dev build; **Native:** Play Billing Library 7+ (`com.android.billingclient:billing-ktx`).
- **Ads:** Google AdMob (`react-native-google-mobile-ads`) / `play-services-ads`.

## Config

Products/subscriptions defined in Play Console; `BILLING` permission auto-added by the library. Server-side receipt validation for anything that matters (use RevenueCat or your backend — never trust the client).

## Pattern

- `BillingService` (contract): `getOfferings()`, `purchase(productId)`, `restore()`, `entitlements$`. A `useEntitlements()` hook gates premium UI. Mock returns fake offerings + a toggleable "pro" entitlement so paywall/upgrade screens build without store setup.
- Paywall is a real premium screen (price, features, CTA, restore, legal links). Handle pending/cancelled/already-owned states.
- Acknowledge purchases (Play requires acknowledgment within 3 days or it refunds), consume consumables.

## Gotchas

- Test with license testers / Play internal testing — purchases don't work in Expo Go or debug without setup.
- Subscriptions: handle grace period, on-hold, upgrades/downgrades/proration.
- Never compute entitlement purely client-side; validate server/RevenueCat.
