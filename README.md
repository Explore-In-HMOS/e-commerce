> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/e-commerce/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# E-commerce-wearable

**Wearable E-commerce App** is designed to deliver a compact shopping experience on HarmonyOS wearables. It enables fast product discovery, quick checkout, and order tracking with a lightweight, watch-friendly UI.

# Preview

<div>
  <img src="screenshots/gif1.gif" width="24%">
  <img src="screenshots/gif2.gif" width="24%">
  <img src="screenshots/gif3.gif" width="24%">
  <img src="screenshots/gif4.gif" width="24%">
</div>

# Use Cases

* To browse products and categories quickly on a wearable screen.
* To search items using text or voice-driven queries.
* To add items to cart and complete checkout in a few taps.
* To save favorites for later purchase.
* To review orders and track delivery status on the go.
* To manage profile and preferences within a compact UI.

# Tech Stack

* **Languages:** ArkTS, ArkUI
* **Frameworks:** HarmonyOS SDK 6.0.1(21), compatible 5.1.0(18)
* **Tools:** DevEco Studio
* **Libraries:** @kit.ArkUI

# Directory Structure

```
AppScope/
|-- app.json5
|-- resources/
commons/
|-- commons_lib/
|   |-- src/
|   |   |-- main/
|   |   |   |-- ets/
entry/
|-- src/
|   |-- main/
|   |   |-- ets/
|   |   |   |-- pages/
features/
|-- features_auth/
|-- features_cart/
|-- features_categories/
|-- features_checkout/
|-- features_home/
|-- features_order/
|-- features_product/
|-- features_profile/
|-- features_search/
```
# Constraints and Restrictions

## Supported Device 

* HarmonyOS wearable devices

# LICENSE

E-commerce Wearable is distributed under the terms of the MIT License.
See the [LICENSE](LICENSE) for more information.