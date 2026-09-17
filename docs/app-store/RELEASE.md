# Afterglow release

## Availability confirmed — September 17, 2026, 5:35 PM EDT

App Store Connect reports version **1.1.0 (3) READY_FOR_SALE**. Monthly Editions is now available on the App Store. The submission and earlier release records below preserve their status at the time they were written.

## Monthly Editions update — September 17, 2026

**Version 1.1.0 (3) was uploaded using the shared App Store Connect API key, processed successfully, and submitted for App Review.** Apple independently reports build `VALID`, audience `APP_STORE_ELIGIBLE`, and version/submission `WAITING_FOR_REVIEW`. Submission time: **10:22:59 AM EDT**. Release mode remains **AFTER_APPROVAL**.

- App Store version: `39f7fda0-bdbe-4f56-a62a-d9e7fd957daa`.
- Build/delivery ID: `085f3983-5074-4808-973f-2542a621ea49`.
- Review submission: `4e69dd99-0c75-48e3-bb08-74d37093e264`.
- Review: https://appstoreconnect.apple.com/apps/6810297231/distribution/reviewsubmissions/details/4e69dd99-0c75-48e3-bb08-74d37093e264
- Signed archive: `build/Afterglow-1.1.0-3.xcarchive`; exported IPA: `build/AppStore-1.1.0-3/Afterglow.ipa`.
- Archive, export, and upload evidence: `build/release-1.1.0-archive.log`, `build/release-1.1.0-export.log`, `build/release-1.1.0-api-upload.log`.
- Portable release evidence: `releases/1.1.0-3.json`; release notes: `WHATS-NEW-1.1.0.txt`.

Includes Monthly Editions and the prior collection/delete fixes. The project and generator now use 1.1.0 / build 3. No app logic changed in this release task: the September 15 verification remains 14 core tests plus 21 successful functional UI executions. Known keyboard layout warnings and subscription lifecycle coverage limits remain documented in `../THREE-PASS-VERIFICATION-2026-09-15.md`.

Archive identity/version and strict code-signature validation passed; no local StoreKit catalog is bundled. Apple reported zero upload validation errors or warnings. The new App Store version has the tested build selected, updated description/release notes and reviewer instructions, inherited reviewer contact information, and all four existing campaign screenshots in COMPLETE state. Website, support, privacy, and terms returned HTTP 200. Monthly and yearly subscriptions were both APPROVED and were not changed or resubmitted.

API access uses `ASC_KEY_ID`, `ASC_PRIVATE_KEY`, and `ASC_KEY_TYPE` from `/Users/ethan/.config/app-store-connect/.env`. No credentials are committed. The temporary private signing-key file used by altool was removed after upload. With this Xcode 27 altool version, the individual key required `--api-key-subject user` and an explicitly empty `--api-issuer` argument; omitting the issuer argument failed local CLI validation before uploading.

The API also confirmed that the original 1.0 release is READY_FOR_SALE. The earlier 1.0.1 (2) build is VALID but was not released; this 1.1.0 update supersedes that pending update. Version 1.1.0 is **not live yet**; it is awaiting Apple's review.

## Bug-fix update — September 12, 2026

Version **1.0.1 (2)** was signed, archived, and successfully uploaded to App Store Connect at **5:03:36 PM EDT** on September 12, 2026. Xcode reported `Upload succeeded` and `Uploaded package is processing`.

- Includes the September 12 collection protection and delete-confirmation fixes; audit evidence: `docs/BUG-AUDIT-2026-09-12.md`.
- Signed archive: `build/Afterglow-1.0.1-2.xcarchive`.
- Archive/upload logs: `build/update-1.0.1-archive.log` and `build/update-1.0.1-upload.log`.
- Bundle identity and version verified from the archived app; code-signature verification passed; the local StoreKit test catalog is absent from the distribution app.
- Release notes prepared in `docs/app-store/WHATS-NEW-1.0.1.txt`.
- Xcode project and project generator both use version 1.0.1 and build 2.

**Upload only: this update has not been attached to an App Store version or submitted for review in this session.** Browser control was unavailable, and no authenticated App Store Connect API/CLI for review submission was available. Processing completion and the current status of the original submission were not verified. The September 9 submission record below is historical.

## Original release — September 9, 2026

App Store Connect: https://appstoreconnect.apple.com/apps/6810297231/distribution
Apple ID: 6810297231
Bundle ID: com.akaethan.afterglow
Version: 1.0 (1)
Team: 36Z7299V35

Signed archive: build/Afterglow-Release.xcarchive
Distribution IPA: build/AppStore/Afterglow.ipa
Upload: succeeded, 2026-09-09 11:34:57 EDT

Website: https://afterglow-tan-rho.vercel.app
Support: /support/
Privacy: /privacy/
Terms: /terms/

Four editorial campaign screenshots uploaded in the 6.9-inch slot, in this order: Cover Worthy, Entirely You, Signature Styles, Daily Inspiration. Each is 1320 x 2868, RGB PNG. The 6.5-inch slot inherits this set. Original simulator captures remain preserved; test-purchase dialogs are excluded from public screenshots. Production assets and reproduction instructions: docs/app-store/campaign-v2/.

Monthly product: com.afterglow.app.plus.monthly
Yearly product: com.afterglow.app.plus.yearly
US configured pricing: $2.99/month and $14.99/year.

App contains local-only photo storage, no account system or public UGC feed, no analytics/ad SDKs. Apple handles subscriptions. Support correspondence is described in the published privacy policy.

App Store subscription group ID: 22371737
Monthly Apple ID: 6810299572
Yearly Apple ID: 6810300428
Both production products configured with the intended USD prices, localized display names, review screenshot, and global subscription availability.

Both subscription products are level 1 in the same group, so monthly/yearly are equivalent service options. App version 1.0, both products, and the group localization were submitted together in one review submission.

Website version 2 deployed successfully on September 9, 2026. Homepage, privacy, support, and terms return HTTP 200 without authentication. Website source commit: 852b0c6c2d158aea0c754c7fab01ab8c947ef237.

Original submission: 69617063-5f60-4216-a7c1-f69bdd010862
Submitted: September 9, 2026, 11:59 AM EDT
Original Apple confirmation: 4 Items Submitted. That submission was subsequently removed to replace the public screenshots.
Review: https://appstoreconnect.apple.com/apps/6810297231/distribution/reviewsubmissions/details/69617063-5f60-4216-a7c1-f69bdd010862
Approval and public App Store availability remain pending.

Synchronization update, September 9, 2026: App Store support, marketing, description privacy link, and App Privacy URL were saved with the Vercel address. The original Sites host was updated to version 3 to preserve current content for the links embedded in build 1.0 (1). All 11 public website files match across both hosts and local source after excluding hosting-injected scripts from HTML comparison. That website synchronization did not restart review; the later screenshot campaign replacement required removal and resubmission.

## September 9 submission — campaign replacement (historical)

Submission: beec5e9c-f823-4d9e-883c-584eff3eb4ef
Submitted: September 9, 2026, 4:38 PM EDT
Apple confirmation: 4 Items Submitted. Status: Waiting for Review.
Review: https://appstoreconnect.apple.com/apps/6810297231/distribution/reviewsubmissions/details/beec5e9c-f823-4d9e-883c-584eff3eb4ef

The new campaign set replaces all four public screenshots. The app remains version 1.0 (1), submitted together with Afterglow Plus Monthly, Afterglow Plus Yearly, and the Afterglow Plus subscription group. Prices, StoreKit review screenshots, release mode, and native code are unchanged. Draft submissions remaining: 0. Apple approval and public availability remain pending.
