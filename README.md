# Afterglow

**Your life. Cover worthy.**

A native SwiftUI iPhone app that turns everyday photographs into collectible editorial covers. Built for iOS 18 and later, with no third-party dependencies.

## The experience

- Today: a photographic cover, a daily creative invitation, and one obvious place to start.
- Editor: Apple's photo picker, a live headline and caption, five moods, and three art-directed cover styles.
- Collection: covers persist privately on the device, including their photographs. Reopen, share, or delete any cover.
- Monthly Editions: saved covers automatically become personal monthly issues, with a chronological reader, a mood summary, and a shareable editorial poster featuring up to six recent covers.
- Export: native image sharing at 1080 pixels wide on Free and 2160 pixels wide on Plus.
- Plus: StoreKit 2 subscriptions, verified entitlements, purchase updates, restoration, expiration checks, and subscription management.
- Motion: spring-driven cover reveal, interactive card tilt, matched tab selection, native sheets, immediate press feedback, and reduced-motion alternatives.

## Open and run

Open `Afterglow.xcodeproj` in Xcode, choose the **Afterglow** scheme and an iPhone simulator, and Run. The shared scheme includes the local `AfterglowTests/Afterglow.storekit` catalog for simulated purchases. No paid Apple Developer account is required to use the simulator.

On this machine, Xcode is installed on the external volume. Use its developer directory without changing the global Xcode selection:

```sh
export DEVELOPER_DIR='/Volumes/Macbook SSD/Applications/Xcode.app/Contents/Developer'
xcodebuild -project Afterglow.xcodeproj -scheme Afterglow \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath build build
```

To use an actual iPhone, select your development team under Signing & Capabilities, select the connected iPhone, and Run.

## Price

Free download with optional Plus at **US $2.99/month** or **$14.99/year**. Annual pricing is about 25% below Unfold Plus's listed $19.99 yearly product. See `docs/PRICING.md` for sources, comparisons, and product identifiers. Both production products are configured in App Store Connect. The monthly plan is selected by default; live localized prices come from StoreKit.

## App Store release

**Afterglow: Photo Covers**, version **1.0 (1)**, was uploaded and submitted to Apple on September 9, 2026. The submission includes the app, both Plus subscriptions, and the subscription group. Its last verified status on September 9 was **Waiting for Review**; the September 12 code audit did not recheck or change that submission.

- Bundle ID: `com.akaethan.afterglow`
- App Store Connect: https://appstoreconnect.apple.com/apps/6810297231/distribution
- Website: https://afterglow-tan-rho.vercel.app
- Deployment instructions and existing App Store links: `docs/WEBSITE-DEPLOYMENT.md`
- Support, privacy, and terms are published on the website.
- Four editorial campaign screenshots are uploaded; production assets and their renderer are documented in `docs/app-store/campaign-v2/README.md`. The signed archive and IPA are in `build`.

The September 12 audit fixes collection deletion edge cases and expands regression coverage. **Version 1.0.1 (2) was successfully uploaded on September 12 at 5:03 PM EDT**, and Apple began processing it. The update has not yet been attached to a release or submitted for review. See [the bug audit](docs/BUG-AUDIT-2026-09-12.md) for current results and limitations, `docs/VALIDATION.md` for historical validation, and `docs/app-store/RELEASE.md` for release records. Full sandbox subscription lifecycle validation remains incomplete.

## Data and implementation

Photos are downsampled on import and saved in the app's private Application Support directory. The collection index uses atomic writes. Failed writes roll back the new image, and an unreadable collection is never silently replaced. There is no server, analytics SDK, advertising, tracking, or account requirement. Apple handles purchases. Removing the app removes its local collection; it does not cancel an Apple subscription.

Monthly Editions is new development added September 15 and is **not included in the previously uploaded 1.0.1 (2) binary**. Open Collection → Monthly Editions to try it. Editions and 1080 × 1440 poster exports are free; Plus includes 2160 × 2880 poster exports at the existing subscription prices. An empty collection shows a clearly labeled sample, without adding sample covers to the user's archive. Editions use the dates and moods already saved in the collection; no new permissions or data migration are required. See [the feature notes](docs/MONTHLY-EDITIONS.md).

The UI is split into the root navigation, cover editor/detail, shared artwork/design components, and membership screens. The app icon and all cover typography are rendered locally. See `docs/ASSET-CREDITS.md` for sample photo sources.

## Verification

The project contains XCTest coverage for persistence, deletion, invalid input, corrupt storage protection, image downsampling, all export sizes, and the subscription lifecycle. UI tests exercise creating a cover, opening the native share sheet, persistence across relaunch, deletion, Plus navigation, and locked style previews. See `docs/VALIDATION.md` for the actual results and any environment-specific limitations.

```sh
xcodebuild -project Afterglow.xcodeproj -scheme Afterglow \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath build -parallel-testing-enabled NO test
```

`--uitesting` keeps UI-test covers in a separate local collection. It does not bypass paid entitlements.
