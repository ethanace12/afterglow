# Three-pass verification — September 15, 2026

**Status: incomplete. Zero complete regression passes in this attempt.**

The user requested three runs of the completed app and fixes for any bugs found. This attempt tested source commit `15ed870f6a3ce24af546ef43d82734bcebff69d7`, including the final Monthly Editions thumbnail and reader refinements. No new application defect was reproduced and no production code was changed.

## Verified evidence

- The final source previously passed the generic-iPhone Release build and static analysis (`build/editions-release-final.log`).
- The app and test targets compiled with Xcode 27.0 (27A266a) for an iPhone 17e / iOS 27.0 simulator. Compilation is not a passing test result.
- A direct simulator launch returned an application process ID, and a screenshot visibly showed the fully rendered Afterglow home screen. This verifies one startup only, not the requested three full passes. The local capture is `/tmp/afterglow-current-launch.png`.

## Incomplete checks

The core-test runner stalled before any test case started, both on the older iOS 26.5 simulator and a new dedicated iOS 27.0 simulator. Retrying after opening Xcode's device application and testing without the local StoreKit configuration did not resolve the stall. The temporary diagnostic scheme was removed.

The final UI attempt requested all seven non-purchase UI scenarios, repeated three times with a relaunch between repetitions. It stalled before the first test case and was interrupted. It produced no passing or failing app assertions. Evidence: `build/three-pass-ui-final.log` and `build/ThreePass-UI-Final.xcresult`.

A separate three-startup check also stopped on its first launch command after a 50-second timeout. Evidence: `build/three-launch-checks/results.json`. This is not counted as three launches or as a reproduced application crash.

The physical iPhone attempt failed while waiting for the destination because Apple required the phone to be unlocked to enable development services (`build/three-pass-device.log`). A subsequent device-status query timed out initializing CoreDeviceService. The user has been asked to unlock the connected phone and reply when ready. Other projects' test processes and global device services were left running.

## Remaining work

1. Restore a responsive test destination; for the physical iPhone, unlock it and keep it awake and connected.
2. Run the 14 core tests, including the new bounded-thumbnail test. The separate StoreKit lifecycle limitation remains documented in the bug audit.
3. Complete three repetitions of the seven non-purchase UI scenarios: tab navigation, editor validation and draft retention, create/share/relaunch/delete, Monthly Editions preview/reader/export/persistence, maximum accessibility text, settings/privacy/photo-picker cancellation, and Plus/premium previews.
4. Fix any reproduced defects and repeat the affected checks before declaring completion.

The simulator command for the requested UI coverage is:

```sh
export DEVELOPER_DIR='/Volumes/Macbook SSD/Applications/Xcode.app/Contents/Developer'
xcodebuild test -project Afterglow.xcodeproj -scheme Afterglow \
  -destination 'platform=iOS Simulator,id=92F855FB-875F-4609-8821-FE84A6650C0A' \
  -derivedDataPath build/ThreePass \
  -parallel-testing-enabled NO \
  -only-testing:AfterglowUITests \
  -skip-testing:AfterglowUITests/AfterglowUITests/testZMonthlyPurchaseAndRestore \
  -test-iterations 3 -test-repetition-relaunch-enabled YES \
  -test-timeouts-enabled YES \
  -default-test-execution-time-allowance 120 \
  -maximum-test-execution-time-allowance 180
```

The purchase scenario is deliberately separate because an already-active local test subscription changes its initial conditions. No production transaction was initiated in this attempt. Prior passing test counts in `MONTHLY-EDITIONS.md` are historical and do not substitute for these remaining checks. No new build was uploaded or submitted to Apple in this verification attempt.
