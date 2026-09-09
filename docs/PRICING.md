# Afterglow pricing

US launch pricing, researched September 9, 2026.

| Plan | Price | Includes |
| --- | --- | --- |
| Free | $0 | Unlimited Editorial covers, five moods, personal collection, 1080-pixel image exports |
| Plus monthly | $2.99/month | All three styles and 2160-pixel image exports |
| Plus yearly | $14.99/year | Same Plus features, billed annually |

The nearest reference is Unfold's photo and story template product. Its US App Store listing includes Unfold Plus at $19.99 yearly and a $2.99 monthly option, alongside a separate $4.99 monthly SKU. Our annual plan is 25.01% below the listed $19.99 plan. The monthly plan is $2.99, as requested by the owner, matching the listed $2.99 option. App Store listings can contain legacy offers; these are comparisons with listed products, not claims that every customer sees the same paywall.

- Unfold: https://apps.apple.com/us/app/unfold-reels-story-maker/id1247275033?platform=mac
- Tezza lists Pro at $39.99/year and $6.99/month in its description: https://apps.apple.com/us/app/tezza-aesthetic-photo-editor/id1393061654
- SCRL lists multiple annual purchases including $19.99 and $34.99: https://apps.apple.com/us/app/scrl-photo-collage-maker/id1289057196

Afterglow is a focused product with a smaller toolset than these established editors. The price reflects that. No trial or fabricated countdown is used. Annual billing and renewal terms are shown explicitly. Prices in the live app come from StoreKit's localized displayPrice; unavailable products show no fallback price, and purchasing stays disabled.

## Store products to create

Subscription group: **Afterglow Plus**. Both subscriptions give the same level of access.

- `com.afterglow.app.plus.yearly` — 1 year — US base price $14.99
- `com.afterglow.app.plus.monthly` — 1 month — US base price $2.99

The local StoreKit catalog configures these values for testing. Both production subscriptions were separately created in App Store Connect with these US base prices and Apple-generated localized prices, and submitted with app version 1.0 on September 9, 2026. Both are level 1 within Afterglow Plus because they provide the same features. Apple approval is pending.

## Why the free tier exists

A person can create and share a complete cover before paying. A restrained Afterglow masthead makes the output recognizable. The daily invitation gives people a reason to return, while the personal collection accumulates value over time. The upgrade is offered through style exploration and high-resolution output. There are no claims of guaranteed growth, paid users, or fabricated community activity.
