# Monthly Editions — September 15, 2026

Afterglow turns individual covers into a personal monthly publication. The Collection entry opens editions generated from the existing local archive. Each month has a chronological, swipeable reader and a designed 3:4 poster. Posters feature the latest six covers; the reader includes every cover that month. Mood counts describe the user's recorded moods across the whole month, rather than inferring emotions from images.

## Experience

- Switch between saved months; month groups use the device's local calendar and distinguish different years.
- Read covers with native horizontal paging or labeled Previous/Next buttons. Buttons at the beginning and end are disabled. Each page retains its date, headline, caption, and mood.
- Share an actual rendered poster through Apple's native share sheet. Free exports are 1080 × 1440; Plus exports are 2160 × 2880. The existing $2.99 monthly and $14.99 yearly prices are unchanged.
- New users see a clearly labeled three-style sample with no export button. Sample content is never inserted into the saved collection.
- Edition controls support Dynamic Type. Programmatic page/month transitions respect Reduce Motion. The poster itself keeps a fixed print composition for consistent exports.

## Storage and performance

Editions are derived from covers, so removing a cover removes it from future editions without leaving a second stored copy. No schema migration, server, permissions, tracking, or account is introduced. Sharing fails with an explicit message if an included photograph is missing, without changing the collection.

Edition images are downsampled for previews and export. The reader resolves images only for the active and adjacent pages. Export prepares at most six bounded-size images and disables repeated export taps while preparing the poster. The final render happens locally.

## Validation

**Final runtime verification is now complete:** the final source passed all 14 core tests, including bounded thumbnails, and seven UI scenarios repeated three times (21 successful executions) on iOS 27.0. The headline-test gesture correction, runtime warnings, and subscription exclusions are recorded in [THREE-PASS-VERIFICATION-2026-09-15.md](THREE-PASS-VERIFICATION-2026-09-15.md). The initial results and startup blockers below are historical.

The first pass ran 13 core/edition unit tests with zero failures and 3 UI scenarios with zero failures on iPhone 17e / iOS 26.5. The UI scenarios cover the existing create/share/relaunch/delete workflow, the edition preview with maximum accessibility text, and sample preview → create two covers → read forwards/backwards → share poster → relaunch and reopen the edition.

The expanded regression tests cover year separation, local month boundaries across daylight-saving time, chronological ordering, six-cover poster selection, full-month mood counts, removal from derived editions, every 1–6-cover layout at both export resolutions, and bounded thumbnails with missing-photo handling.

Evidence: `build/Editions-Unit.xcresult`, `build/Editions-UI.xcresult`, and `docs/screenshots/editions-2026-09-15/`. The StoreKit lifecycle test was excluded from these runs because purchase logic is unchanged and the prior environment limitation is documented in `docs/BUG-AUDIT-2026-09-12.md`.

The final source, including downsampled thumbnails and dimmed disabled paging buttons, passed the generic-iPhone unsigned Release build and static analysis (`build/editions-release-final.log`). Runtime rechecks after those refinements stalled before tests started. Attempts included the original dedicated iPhone 17e, restarting it, splitting out the core tests, and a fresh dedicated simulator that stalled during initial system data migration. A direct install/relaunch attempt also stalled. Those attempts were interrupted and are not counted as passing or as app-test failures. The newly added thumbnail test compiled but did not execute. The screenshots and 13-unit/3-UI passing totals above are from before the final memory and button-opacity refinements. That outstanding runtime verification was subsequently completed in the three-pass run linked above.

## Release status

Included in **1.1.0 (3)**, uploaded and submitted through the App Store Connect API on September 17, 2026. App Store Connect confirmed **READY_FOR_SALE** on September 17, 2026 at 5:35 PM EDT; the update is now live. See [the release record](app-store/RELEASE.md). The earlier 1.0.1 (2) binary lacks Monthly Editions. The current listing retains the four existing campaign screenshots and now describes Monthly Editions.
