# Afterglow release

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

## Current submission — campaign replacement

Submission: beec5e9c-f823-4d9e-883c-584eff3eb4ef
Submitted: September 9, 2026, 4:38 PM EDT
Apple confirmation: 4 Items Submitted. Status: Waiting for Review.
Review: https://appstoreconnect.apple.com/apps/6810297231/distribution/reviewsubmissions/details/beec5e9c-f823-4d9e-883c-584eff3eb4ef

The new campaign set replaces all four public screenshots. The app remains version 1.0 (1), submitted together with Afterglow Plus Monthly, Afterglow Plus Yearly, and the Afterglow Plus subscription group. Prices, StoreKit review screenshots, release mode, and native code are unchanged. Draft submissions remaining: 0. Apple approval and public availability remain pending.
