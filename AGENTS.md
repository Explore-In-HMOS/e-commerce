# E-commerce-wearable

HarmonyOS smart watch shopping demo with a modular (HAR per feature) layout. A loader page reads a mock catalog from JSON in `AppScope/resources/rawfile/endpoints/`, then opens a round menu with home, search (text and voice), categories, cart, checkout, orders with a tracking timeline, wishlist, profile and settings. Extras: a spin-the-wheel discount dialog, a product "3D" view, a simulated phone connection card, keyword voice commands and three service widgets (order status, quick actions, flash sale). There is no backend; orders, wishlist and recently viewed are in-memory mock data, only search history is persisted (Preferences). Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` in every module |
| Language | ArkTS with ArkUI, Stage model, one `Navigation` (`NavPathStack` provided as `pageInfos`) with a `navDestination` builder |
| SDK | Target HarmonyOS 6.0.1(21), compatible 5.1.0(18) (`build-profile.json5`) |
| Kits | ArkUI, Ability Kit, ArkData (`preferences`), Core Speech Kit (`speechRecognizer`), Audio Kit (`audio` capturer), Localization Kit, ArkGraphics 3D (`Scene`), Form Kit (widgets), Crypto Architecture Kit (`cryptoFramework.createRandom`), Sensor Service Kit (`vibrator`), Core File Kit (backup) |
| Permissions | `ohos.permission.VIBRATE` (`entry/src/main/module.json5`). `VoiceSearchPage` requests `ohos.permission.MICROPHONE` at runtime, which is not declared |
| SysCaps | `SystemCapability.AI.SpeechRecognizer` (entry `syscap.json`); `features_search` adds `SystemCapability.AI.HiAIFoundation` |
| Modules | `entry` (HAP) plus HARs `commons_lib`, `features_home`, `features_search`, `features_categories`, `features_cart`, `features_checkout`, `features_order`, `features_product`, `features_profile`, `features_auth` (placeholder `MainPage` only, not used) |
| Third-party packages | None; HARs are linked with `file:` paths in `entry/oh-package.json5` |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/NavigationContainer.ets` | Entry page loaded by `EntryAbility`: loads data, provides `cart`, `products`, `selectedProduct`, `selectedOrder`, maps route names (`Main`, `ProductDetail`, `Checkout`, `OrderDetail`, `ProfileEdit`, `Product3D`, `Settings`, `Reorder`, `VoiceSearch`, `Model3DViewer`) |
| `entry/src/main/ets/pages/Main.ets` | Watch menu and in-page sections (`Wearable*Page.ets`), voice overlay, connection card, spin wheel |
| `entry/src/main/ets/pages/Index*.ets`, `gamification/WheelOfFortune.ets` | Tab-based variant and standalone wheel page, listed in `main_pages.json` but not opened by the app |
| `entry/src/main/ets/formability/`, `widget/pages/` | `EntryFormAbility` and the three widgets (`form_config.json`) |
| `commons/commons_lib/` | Models (cart, order, product, wishlist, review, address), `ProductDataService` (rawfile JSON loader), `MobileConnectionService` (simulated), `VoiceCommandManager` (text pattern parser), spin wheel dialog, `SearchHistoryManager` |
| `features/features_*/src/main/ets/components/` | Screens per feature; each HAR exports through its `Index.ets` |
| `AppScope/resources/rawfile/endpoints/*.json` | Mock catalog: products, categories, subcategories, tags, comments, images |
| `AppScope/resources/rawfile/images/products/<id>/` | Product images and videos, mapped by `ProductMapper.ets` |

## Before it runs

- This workspace copy is a sparse clone: `AppScope/resources/rawfile/images/products/`, the GIFs in `screenshots/` and files of 1 MiB or more are not checked out. Run `git sparse-checkout disable` before building, or product images and videos are missing.
- `Model3DViewerPage` loads `images/products/<id>/model.glb`; no `.glb` file is in the repo and no code pushes `Model3DViewer`. The reachable `Product3D` route uses image-based `Product3DView`.
- Voice search needs a real watch with Speech Kit and microphone access; declare `ohos.permission.MICROPHONE` in `entry/src/main/module.json5` before testing it.

## Build and run

1. Open the repository root in DevEco Studio 6.0.1 or later (SDK API 21); the first sync runs `ohpm install` and links the local HARs.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default`.
4. Run on a watch or the emulator. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- New screens go into the matching `features_*` HAR and are exported from its `Index.ets`; shared models and services go into `commons_lib`. Register new routes in `NavigationContainer.routerMap`.
- The first line of `README.md` is the catalog index note; keep it first.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
