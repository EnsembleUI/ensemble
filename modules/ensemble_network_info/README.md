# ensemble_network_info

`ensemble_network_info` provides Wi-Fi and network metadata to Ensemble through `network_info_plus`.

## Overview

This is an optional native-capability module. `NetworkInfoImpl` implements Ensemble's `NetworkInfoManager` contract and returns Wi-Fi name, BSSID, IP addresses, gateway, broadcast address, subnet mask, and location-permission status.

## Features

- Reads Wi-Fi name, BSSID, IPv4, IPv6, gateway IP, broadcast address, and subnet mask.
- Returns all network fields together through `getNetworkInfo()`.
- Checks and requests location permission before mobile Wi-Fi SSID/BSSID access.
- Returns `null` for Wi-Fi name and BSSID on web according to the source code.

## Installation / Setup

Use this package from inside the Melos workspace:

```bash
melos bootstrap
```

## Usage

The package entry point is `package:ensemble_network_info/ensemble_network_info.dart`, which exports `NetworkInfoImpl`. The core runtime contains network-info action wiring, but this package does not include a complete Ensemble YAML example. Usage examples are not currently available in this package. See the source files under `lib/` for implementation details.

## Configuration

No additional configuration was found in this package. Host apps must configure platform location permissions when Wi-Fi SSID/BSSID access requires them.

## Platform Support

| Platform | Supported | Notes |
| -------- | --------: | ----- |
| Android | Yes | Source checks `Platform.isAndroid` for Wi-Fi name and BSSID access. |
| iOS | Yes | Source checks `Platform.isIOS` for Wi-Fi name and BSSID access. |
| Web | No | Source returns `null` for Wi-Fi name and BSSID when `kIsWeb` is true. |
| macOS | Unknown | No macOS-specific evidence was found. |
| Windows | Unknown | No Windows-specific evidence was found. |
| Linux | Unknown | No Linux-specific evidence was found. |

## Permissions

The source checks `Geolocator.isLocationServiceEnabled()`, checks location permission, and requests permission when it is denied. Platform manifest entries and iOS usage descriptions are not declared in this package.

### Local network permission (Android 17+)

Apps targeting SDK 37 need this permission to reach devices on the local network. Declare it in the app's own `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_LOCAL_NETWORK" />
```

Or let the starter script add it:

```bash
dart scripts/modules/enable_network_info.dart platform=android localNetworkPermission=true
```

On Android 17, declaring it blocks local access until the user allows it, even if the app targets a lower SDK.

#### Request the permission

`requestLocalNetworkPermission` prompts only if needed, so you don't have to check first:

```yaml
requestLocalNetworkPermission:
  onAuthorized: # allowed, or not needed on this device
    executeAction:
      name: connectToDevice
  onDenied: # refused
    executeAction:
      name: showNoAccessMessage
  onNotDetermined: # prompt dismissed without an answer
    executeAction:
      name: showNoAccessMessage
  onError: # setup problem, e.g. the manifest entry is missing
    executeAction:
      name: showSetupError
```

All callbacks are optional:

- Without `onNotDetermined`, a dismissed prompt runs `onDenied`.
- Without `onError`, a setup problem throws an error. It never runs `onDenied`.

`event.data.status` is `granted`, `denied`, `permanentlyDenied` (only the app settings can change it), `notDetermined`, `notRequired` (iOS, web, Android 16 and lower) or `error` (details in `event.error`).

On iOS, `onAuthorized` doesn't mean the user allowed access. iOS has its own local network permission and shows that prompt on the first local connection, so handle connection failures in your app.

#### Check the permission

`checkPermission` with type `localNetwork` never prompts:

```yaml
checkPermission:
  type: localNetwork
  onAuthorized: # allowed, or not needed on this device
    executeAction:
      name: connectToDevice
  onDenied: # refused, but Android can ask again
    executeAction:
      name: showNoAccessMessage
  onNotDetermined: # not asked yet, or permanently denied
    executeAction:
      name: askForAccess
```

- Only a request can report `permanentlyDenied`. Android doesn't expose it, so `checkPermission` runs `onNotDetermined` in that case.
- `checkPermission` has no `onError`. Setup problems also run `onNotDetermined`, and it doesn't fall back to `onDenied`.

## API Reference

| API | Type | Description |
| --- | ---- | ----------- |
| `NetworkInfoImpl` | Service | Implements Ensemble's `NetworkInfoManager` using `network_info_plus`. |
| `getNetworkInfo()` | Method | Returns an `InvokableNetworkInfo` with the available Wi-Fi metadata. |
| `hasLocalNetworkPermission()` | Method | Returns whether local network access is allowed, or `null` if not answered yet or permanently denied, without prompting. |
| `requestLocalNetworkPermission()` | Method | Prompts for the local network permission if needed and returns the status. |
| `getLocationStatus()` | Method | Returns the current location permission/service status used by Wi-Fi metadata calls. |

## Development

```bash
melos bootstrap
melos exec --scope="ensemble_network_info" -- flutter analyze
melos exec --scope="ensemble_network_info" -- flutter test
```

## Testing

No package-specific tests were found.

## Related Packages / Modules

- `ensemble`: defines `NetworkInfoManager`, network-info actions, and `InvokableNetworkInfo`.

## Notes for Contributors

- Keep examples in sync with source code.
- Update this README when public APIs, permissions, configuration, or platform support changes.
- Do not document unverified behavior.
