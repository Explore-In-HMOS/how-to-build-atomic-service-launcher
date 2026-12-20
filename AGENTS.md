# How to Build Atomic Service Launcher

HarmonyOS smart watch codelab packaged as an atomic service (`bundleType: atomicService`, `installationFree`): a "Service Hub" that lists six sample atomic services, filters them by `AtomicServiceSearch` keyword and category chips, and opens each one as `FullScreenLaunchComponent`, `HalfScreenLaunchComponent` or an `AtomicServiceWeb` page. It offsets the layout below the system capsule (`AtomicServiceBar.getBarRect()`), logs the `WindowStage` lifecycle and hands the hub state over to another device through `onContinue` and component `restoreId`s. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Bundle | `bundleType: "atomicService"`, module `installationFree: true`, ability `continuable: true` |
| Language | ArkTS with ArkUI, Stage model, `Navigation` with a `navDestination` builder (no route map) |
| SDK | HarmonyOS 5.1.0(18), target and compatible (`build-profile.json5`; API 18 is needed for `AtomicServiceSearch` and `HalfScreenLaunchComponent`); hvigor model 6.0.1 |
| Kits | ArkUI (`AtomicServiceSearch`, `AtomicServiceBar`, `AtomicServiceWeb`, `FullScreenLaunchComponent`, `HalfScreenLaunchComponent`, `window`), Ability Kit, Performance Analysis Kit (`hilog`) |
| Permissions | `ohos.permission.INTERNET`, `ohos.permission.DISTRIBUTED_DATASYNC` (`inuse`) |
| Tested on | Huawei Watch 5, wearable emulator (README) |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/entryability/EntryAbility.ets` | `WindowStage` event logging, full-screen layout, `onContinue` packs `hub.*` want params, `onCreate`/`onNewWant` restore them on `LaunchReason.CONTINUATION` into `AppStorage` (`hubState`, `isContinuation`) |
| `entry/src/main/ets/pages/Index.ets` | Hub: capsule offset, continuation banner, search (`restoreId(1)`), category chips, launch components, service list (`restoreId(2)`) |
| `entry/src/main/ets/pages/ServiceWebPage.ets` | `ServiceWebDestination`: `AtomicServiceWeb` for `LaunchStyle.WEB` entries (`restoreId(3)`) |
| `entry/src/main/ets/model/ServiceModel.ets` | `LaunchStyle`, `AtomicServiceItem`, `HubState`, `getServiceCatalog()` with the appIds and web URL |
| `entry/src/main/ets/components/ServiceFrame.ets` | Round-screen root container with title and subtitle |
| `entry/src/main/ets/components/ServiceCard.ets` | Pressable service card with a Full / Quick / Web badge |

## Before it runs

- The `appId` values in `getServiceCatalog()` (`ServiceModel.ets`) are placeholders. Replace them with appIds of real atomic services from AppGallery Connect; otherwise the launch components only reach their `onError` callback.
- The `svc-news` web entry and the `targetUrl` default in `ServiceWebPage.ets` are the literal string `'Your web page'`: put a real URL there before testing `AtomicServiceWeb`.
- An atomic service needs AGC signing while signed in on a real device. For quick emulator runs the README suggests switching `bundleType` to `app` temporarily; do not commit that change.
- Handoff needs two real devices on the same Huawei ID with Bluetooth, Wi-Fi and multi-device collaboration on. The module only declares `wearable`, so a phone target would need `phone` added to `deviceTypes`.
- `AtomicServiceBar` can be missing on the Previewer; the layout then uses a zero offset.

## Build and run

1. Open the repository root in DevEco Studio 5.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature while signed in (required for atomic services).
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch or the emulator. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Keep the `restoreId` values unique per component; migration reattaches state by these ids.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
