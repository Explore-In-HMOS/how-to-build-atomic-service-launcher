> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS-Wearable Index](https://github.com/Explore-In-HMOS-Wearable/hmos-index).

# How to Build Atomic Service Launcher

This codelab demonstrates how to build a wearable atomic service discovery and launch platform on HarmonyOS. Users browse a catalog of atomic services, search for them on-watch, launch them in full-screen (immersive), half-screen (bottom sheet), or embedded web form, and migrate an in-progress session seamlessly from watch to phone.

In this guide, you will learn how to structure an atomic service (`bundleType: atomicService`), read the system service capsule geometry with **AtomicServiceBar**, implement on-watch discovery with **AtomicServiceSearch**, embed web content with **AtomicServiceWeb**, present services with **FullScreenLaunchComponent** and **HalfScreenLaunchComponent**, lay out content in a **Frame**-based root container, tag components with **Distributed Migration Identifiers** (`restoreId`) for watch-to-phone handoff, and manage the full **WindowStage** lifecycle including creation, foreground, restore, and destruction stages.

# Preview

<div>
  <img src="screenshots/hub_home.png" width="24%" />
  <img src="screenshots/hub_search.png" width="24%" />
  <img src="screenshots/hub_launch.png" width="24%" />
</div>

# Use Cases

1. Users can discover atomic services on the watch by searching (`AtomicServiceSearch`) or tapping category chips, without installing full applications (`installationFree`).
2. Services launch in the presentation style that fits the interaction: immersive full screen for focused experiences (workouts, breathing), bottom-sheet half screen for quick glances (weather, transit, notes), or embedded web content for lightweight information services.
3. An in-progress session — search keyword, selected service, and list position — migrates from watch to phone through `onContinue()` and component `restoreId` tags, and the phone shows a "Continued from your watch" banner on arrival.
4. The service window lifecycle (creation, shown/active/inactive/hidden, restore after migration, destruction) is observed and logged through `WindowStage`, providing a template for lifecycle-aware wearable services.

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS 6.0.1
- **Tools**: DevEco Studio (matching the 6.0.1 SDK)
- **Libraries / Components**: 
  - @kit.ArkUI 
  - @kit.AbilityKit 
  - @kit.PerformanceAnalysisKit

## Required Permissions

- `ohos.permission.INTERNET`
- `ohos.permission.DISTRIBUTED_DATASYNC`

# Directory Structure

```
│
├───entryability
│       EntryAbility.ets          # WindowStage lifecycle + onContinue migration
│
├───components
│       ServiceFrame.ets          # Frame: round-bezel-safe root container
│       ServiceCard.ets           # Color-coded, press-animated service card
│
├───model
│       ServiceModel.ets          # Service catalog + migratable HubState
│
├───pages
│       Index.ets                 # Hub: search, chips, bar rect, launch surfaces
│       ServiceWebPage.ets        # AtomicServiceWeb embedded content page
```

# Constraints and Restrictions

## Supported Devices

- Huawei Watch 5
- HarmonyOS wearable emulator (UI, navigation, web page, lifecycle logs)

## Limitations

- `FullScreenLaunchComponent` and `HalfScreenLaunchComponent` resolve real atomic services only; the placeholder `appId` values in `ServiceModel.ets` must be replaced with appIds provisioned in AppGallery Connect, otherwise taps trigger the `onError` callback.
- Watch-to-phone migration cannot be tested on Previewer or Emulator; it requires two real devices signed into the same Huawei ID with Bluetooth, Wi-Fi, and Multi-Device Collaboration enabled.
- Running as `bundleType: atomicService` on a real device requires AGC auto-signing while logged in; for quick emulator iteration, `bundleType` can be temporarily switched to `app`.
- The system service capsule (`AtomicServiceBar`) may be absent on the Previewer; the layout falls back to a zero offset.
- Network access is required for AtomicServiceWeb pages and embedded service launches.

# License

**How to build an Atomic Service Hub for Wearables** is distributed under the terms of the MIT License.
See the [LICENSE](LICENSE) for more information.
