# Three-pass verification — September 15, 2026

**Completed: 14 core tests passed, followed by 21 successful UI executions (seven scenarios repeated three times). Zero failures or skips in the final selected suites.**

The final run finished at 10:52 AM EDT on an iPhone 17e simulator running iOS 27.0 (24A434), using Xcode 27.0. It verifies the production source from commit `15ed870f6a3ce24af546ef43d82734bcebff69d7`, including the final Monthly Editions thumbnail and reader refinements. The only code change during this verification was to make the headline UI test position its target reliably before opening the keyboard. No new functional application defect was reproduced.

## Results

| Check | Result |
| --- | --- |
| Core storage, image processing, and edition tests | 14 passed |
| UI pass 1 | 7 passed, 0 failures |
| UI pass 2 | 7 passed, 0 failures |
| UI pass 3 | 7 passed, 0 failures |
| Focused rerun of the corrected headline test | 1 passed |

Each UI pass covered tab navigation; blank-headline rejection and draft retention after opening Plus; creating, sharing, reopening, and deleting a cover; maximum accessibility text; Monthly Editions preview, reader boundaries, sharing, and persistence after relaunch; Plus/premium previews; and settings, privacy, and photo-picker cancellation. Every test launches Afterglow, and the persistence scenarios terminate and relaunch it again. Test collections use unique directories isolated from normal saved data.

Core tests verify atomic storage behavior, corrupt-index protection, safe deletion, malformed-photo rejection, import and thumbnail bounds, export dimensions, local-calendar month/year grouping, chronological ordering, six-cover highlights, full-month mood counts, and all poster layouts at both export resolutions.

## Correction and visual review

The initial headline test long-pressed after keyboard layout changed and activated the pinned Save button. Its failure hierarchy showed the finished-cover screen with the unchanged sample headline. The test now scrolls the headline above the fixed Save bar, checks that it is hittable, and waits for the keyboard before selecting text. The focused test and all three final repetitions passed afterward. No entitlement bypass or app behavior was changed to satisfy the test.

The editor, edition reader, sample poster, and largest-text preview were inspected visually. Third-pass captures are in `docs/screenshots/three-pass-2026-09-15/`.

## Evidence and limits

- Core result: `build/ThreePass-Fresh-Core.xcresult` and `build/three-pass-fresh-core.log`.
- Final repeated UI result: `build/ThreePass-Final-UI.xcresult` and `build/three-pass-final-ui.log`.
- Portable Xcode result summaries: `docs/verification/three-pass-2026-09-15/core-summary.json` and `ui-summary.json`. Xcode reports seven distinct UI tests and 21 repeated executions.
- Initial test-gesture failure: `build/ThreePass-Serialized-UI.xcresult`; focused correction: `build/ThreePass-Editor-Fix.xcresult`.
- The final production source had already passed its generic-iPhone Release build and static analysis in `build/editions-release-final.log`.

Xcode emitted an `Invalid frame dimension (negative or non-finite)` runtime warning during headline keyboard focus in each repetition. The activity report gives no source location; no failing assertion, crash, or visible defect was identified from it. It remains recorded, not claimed resolved. Xcode also failed to collect optional simulator diagnostics because its internal process could not find simctl; this did not prevent test execution or passing result bundles.

Purchase/restore UI and programmatic subscription lifecycle tests were intentionally excluded from these repeated suites. Their existing sandbox limitations remain in `BUG-AUDIT-2026-09-12.md`; these results do not establish that every subscription lifecycle case or every possible device configuration is bug-free. Prices and StoreKit production logic were unchanged.

## Earlier blockers and release status

Earlier attempts stalled before any test case and are not counted as passes. The physical phone remained stuck connecting after the user unlocked it; the user then chose simulator testing. Work paused to serialize testing across projects on the overloaded Mac. Afterward, the old simulator had a system-shell/display startup failure. A fresh dedicated simulator completed startup and ran the checks above. No existing simulator data was erased.

After the final run, the test process exited successfully and all Afterglow simulators were confirmed shut down. The test slot was handed to FitUp. No new build was uploaded or submitted to Apple in this verification task. Monthly Editions remains absent from the previously uploaded 1.0.1 (2) binary.
