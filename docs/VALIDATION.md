# Validation

## App Store update — September 17, 2026

Version 1.1.0 (3) passed signed Release archive/export and code-signature verification, uploaded using the shared API key, and completed Apple processing as VALID / APP_STORE_ELIGIBLE. App Store Connect confirmed READY_FOR_SALE on September 17 at 5:35 PM EDT. Only version/build metadata and release documentation changed after the passing runtime checks below. Full release evidence is in [app-store/RELEASE.md](app-store/RELEASE.md).

## Requested three-pass rerun — September 15, 2026

Completed on iPhone 17e / iOS 27.0: **14 core tests passed and all seven functional UI scenarios passed in three consecutive repetitions (21 successful executions), with zero failures or skips in those selected suites.** The headline test gesture was corrected and rerun. Runtime warnings, excluded subscription checks, screenshots, and the earlier environment failures are documented in [THREE-PASS-VERIFICATION-2026-09-15.md](THREE-PASS-VERIFICATION-2026-09-15.md).

## Monthly Editions — September 15, 2026

New edition grouping, reader, mood summaries, and poster exports are covered in [MONTHLY-EDITIONS.md](MONTHLY-EDITIONS.md). That document records feature-specific unit/UI results and visual captures. This feature is not part of the previously uploaded 1.0.1 (2) binary.

## Bug audit — September 12, 2026

The latest source audit, reproduced bugs, fixes, rerun results, and current StoreKit limitations are recorded in [BUG-AUDIT-2026-09-12.md](BUG-AUDIT-2026-09-12.md). After the audit, version 1.0.1 (2) passed signed archive validation and uploaded successfully to App Store Connect on September 12 at 5:03 PM EDT. Apple began processing it; review submission has not been completed. The September 9 results below are historical and do not substitute for the latest checks.

## App Store campaign update

Four campaign screenshots were composed from the original app captures and uploaded at 1320 × 2868 pixels. All exports were verified as RGB PNGs without alpha channels, inspected together and at full size, and checked for headline and supporting-text overflow. App Store Connect accepted all four files. The 6.9-inch slot uses the intended sequence (finished cover, editor, styles, Today), and the 6.5-inch slot inherits the same sequence. Native application code and StoreKit review evidence are unchanged; native tests were not rerun for this image-only update. Campaign sources, font licenses, checksums, and reproduction instructions are in `docs/app-store/campaign-v2/`.

## Release rerun — September 9, 2026

The suite was rerun on iPhone 17 Pro Max / iOS 26.5 after adding support links and making $2.99 monthly the default plan. Result: **8 passed, 0 failed, 1 skipped**. The same simulator StoreKit lifecycle limitation remains.

A signed Release archive and App Store distribution IPA were successfully produced for **com.akaethan.afterglow**, team **36Z7299V35**. The original generic bundle identifier was unavailable, so it was replaced before export. Product IDs remain unchanged. The signed app also installed and launched on the connected iPhone; automated device interaction and sandbox lifecycle testing remain incomplete, as detailed below.

Public website, support, privacy, and terms endpoints all returned HTTP 200 via curl without authentication. The site contains no app accounts, analytics integrations, or payment flow.

Screenshots: `docs/app-store/screenshots` contains original 1320×2868 RGB captures, reviewed visually. Purchase confirmation captures are test evidence only and must not be used as public App Store screenshots.

## Previous result

**8 passed · 0 failed · 1 skipped** across 9 tests.

The final suite ran through Xcode 26.6 on an iPhone 17e simulator, iOS 26.5 (23F77). The initial visual review and create/share/collection tests also ran on an iPhone 17 Pro simulator. Screenshots in `docs/screenshots` show the final iPhone 17e test run and the owner's requested $2.99 monthly price.

The final application also built successfully in **Release for generic physical iOS devices (arm64)**. This was an unsigned build; it is not an App Store archive, TestFlight upload, or physical-device runtime test.

## Passed

- Every cover style renders an image at 1080 and 2160 pixels wide.
- Blank headlines do not create saved files.
- An unreadable collection index is preserved rather than overwritten.
- Imported images are downsampled to a bounded size; malformed images are rejected.
- A saved cover and its photo survive reopening the collection; deletion removes both.
- The UI creates a cover, opens the native image share sheet, survives app relaunch, and deletes the cover.
- Plus navigation, pricing screen, Studio, and locked premium previews work.
- A **$2.99/month Xcode test purchase** unlocks Plus; Restore purchases completes after Apple's simulated authentication; the verified membership survives app relaunch.

The purchase UI test explicitly checks for Apple's test-only disclosure before confirming. No real money was charged. Production membership relies on verified StoreKit transactions; no mock entitlement or UI-test bypass is included in the app.

## One skipped test, and remaining release checks

The programmatic subscription lifecycle test receives `notEntitled` from `SKTestSession.buyProduct` on this simulator. It is skipped only for that specific error, with a message in the test result. Other unexpected errors still fail the test.

The test is retained for a supported environment. **Automated expiration, refunds, pending approvals, and cancellation behavior have not been fully validated in this session.** The application checks verified transaction expiration, revocation, and upgrade status; real sandbox lifecycle testing remains a release requirement.

This environment also returned `SKInternalErrorDomain Code=3` when attempting StoreKit testing directly through the command line. Running the app through the Xcode IDE loaded the local catalog and enabled the successful UI purchase/restore test. Similar simulator behavior is reported on Apple's developer forums: https://developer.apple.com/forums/thread/808030

## Reproducing the test run

1. Use the shared Afterglow scheme and its bundled StoreKit configuration.
2. Select a simulator with no active Afterglow test subscription, or clear the test transaction history in Xcode's StoreKit transaction manager.
3. Run the app once through Xcode so the local catalog is loaded, stop, then use Product → Test.
4. The UI test confirms only local Xcode purchases and simulated authentication. Never substitute a live account or production purchase for this test.

The free-tier and first-purchase tests intentionally start with no existing test subscription. The UI test collection is separated from the regular collection by the `--uitesting` launch argument.

Result bundle: `build/VerifiedTests.xcresult`.

## Physical iPhone check

On the connected iPhone 17 Pro Max, the signed development app installed and launched successfully (bundle `com.akaethan.afterglow`). The attempted automated create/share UI test did not start: the device test runner timed out enabling automation mode. This is a test infrastructure failure, not a passed device interaction test. The simulator create/share flow passed. The App Store upload succeeded on September 9, 2026 at 11:34:57 EDT; Apple began processing version 1.0, build 1.
