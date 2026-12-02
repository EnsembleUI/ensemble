import Flutter
import UIKit
import os

// tvOS 27 only launches apps built with its SDK when they use the UIScene life
// cycle: SceneDelegate (Info.plist) creates the window from Main.storyboard and
// plugins register on the engine it creates.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        registerPackageInfo(engineBridge.pluginRegistry)
        registerDeviceInfo(engineBridge.pluginRegistry)
    }

    // Ensemble uses package_info_plus 9.x, but package_info_plus_tvos needs 10.x,
    // so the app answers package_info_plus's getAll here, as its iOS plugin does.
    // Remove once package_info_plus_tvos can be added.
    private func registerPackageInfo(_ registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "PackageInfoTvos") else { return }
        let channel = FlutterMethodChannel(
            name: "dev.fluttercommunity.plus/package_info",
            binaryMessenger: registrar.messenger()
        )
        channel.setMethodCallHandler { call, result in
            guard call.method == "getAll" else {
                result(FlutterMethodNotImplemented)
                return
            }
            let bundle = Bundle.main
            let receipt = bundle.appStoreReceiptURL?.path ?? ""
            let info: [String: Any?] = [
                "appName": bundle.object(forInfoDictionaryKey: "CFBundleDisplayName")
                    ?? bundle.object(forInfoDictionaryKey: "CFBundleName"),
                "packageName": bundle.bundleIdentifier,
                "version": bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString"),
                "buildNumber": bundle.object(forInfoDictionaryKey: "CFBundleVersion"),
                "installerStore": receipt.contains("CoreSimulator") ? "com.apple.simulator"
                    : receipt.contains("sandboxReceipt") ? "com.apple.testflight" : "com.apple",
            ]
            // Missing keys read as empty strings on the Dart side.
            result(info.compactMapValues { $0 })
        }
    }

    // Same reason for device_info_plus (device_info_plus_tvos needs platform
    // interface 8.x; Ensemble's package_info_plus 9.x keeps device_info_plus on
    // 7.x). Answers getDeviceInfo with the fields IosDeviceInfo.fromMap reads, as
    // device_info_plus_tvos does. Remove once device_info_plus_tvos can be added.
    private func registerDeviceInfo(_ registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "DeviceInfoTvos") else { return }
        let channel = FlutterMethodChannel(
            name: "dev.fluttercommunity.plus/device_info",
            binaryMessenger: registrar.messenger()
        )
        channel.setMethodCallHandler { call, result in
            guard call.method == "getDeviceInfo" else {
                result(FlutterMethodNotImplemented)
                return
            }
            let device = UIDevice.current
            var un = utsname()
            uname(&un)
            func string<T>(_ field: T) -> String {
                withUnsafeBytes(of: field) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
            }
            #if targetEnvironment(simulator)
            let isPhysical = false
            let machine = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? string(un.machine)
            #else
            let isPhysical = true
            let machine = string(un.machine)
            #endif
            let fs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
            let megabyte: UInt64 = 1024 * 1024
            result([
                "name": device.name,
                "systemName": device.systemName,
                "systemVersion": device.systemVersion,
                "model": device.model,
                "localizedModel": device.localizedModel,
                "modelName": Self.appleTvModelName(machine),
                "identifierForVendor": device.identifierForVendor?.uuidString as Any,
                "freeDiskSize": (fs?[.systemFreeSize] as? NSNumber)?.int64Value ?? -1,
                "totalDiskSize": (fs?[.systemSize] as? NSNumber)?.int64Value ?? -1,
                "isPhysicalDevice": isPhysical,
                "isiOSAppOnMac": false,
                "isiOSAppOnVision": false,
                "physicalRamSize": Int(ProcessInfo.processInfo.physicalMemory / megabyte),
                "availableRamSize": Int(os_proc_available_memory() / Int(megabyte)),
                "utsname": [
                    "sysname": string(un.sysname),
                    "nodename": string(un.nodename),
                    "release": string(un.release),
                    "version": string(un.version),
                    "machine": machine,
                ],
            ])
        }
    }

    private static func appleTvModelName(_ identifier: String) -> String {
        switch identifier {
        case "AppleTV5,3": return "Apple TV HD"
        case "AppleTV6,2": return "Apple TV 4K"
        case "AppleTV11,1": return "Apple TV 4K (2nd generation)"
        case "AppleTV14,1": return "Apple TV 4K (3rd generation)"
        default: return identifier
        }
    }
}
