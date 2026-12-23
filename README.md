# Godot iOS Simulator Plugins

Godot iOS plugins for the iOS simulator on Apple silicon Macs.

Some plugins have no arm64 library for the simulator. On an Apple silicon Mac, the Xcode build stops with an error like this:

> While building for iOS Simulator, no library for this platform was found in '.../SharePlugin.xcframework'

For godot-iap, the error says that `GodotIap` is `built for 'iOS'`.

[ShipThis](https://shipth.is/?ref=github_ios_simulator_plugins) uses these files to run Godot games in the simulator.

> [!IMPORTANT]
> These files are only for the simulator. Install them in a copy of your project. For real devices and the App Store, use the original plugin.

## Download

Download the release for your exact plugin version:

| Plugin | Version | Godot | Release |
|--------|---------|-------|---------|
| [AdMob](https://github.com/godot-mobile-plugins/godot-admob) | 7.1 | 4.8 | [AdmobPlugin-7.1](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/AdmobPlugin-7.1) |
| | 7.0 | 4.7 | [AdmobPlugin-7.0](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/AdmobPlugin-7.0) |
| [godot-iap](https://github.com/hyodotdev/openiap/tree/main/libraries/godot-iap) | 4.7.0 | 4.3 or newer | [godot-iap-4.7.0](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/godot-iap-4.7.0) |
| | 4.6.3 | 4.3 or newer | [godot-iap-4.6.3](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/godot-iap-4.6.3) |
| | 4.6.2 | 4.3 or newer | [godot-iap-4.6.2](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/godot-iap-4.6.2) |
| [In-App Review](https://github.com/godot-mobile-plugins/godot-inapp-review) | 5.4 | 4.8 | [InappReviewPlugin-5.4](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/InappReviewPlugin-5.4) |
| | 5.3 | 4.7 | [InappReviewPlugin-5.3](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/InappReviewPlugin-5.3) |
| [Notification Scheduler](https://github.com/godot-mobile-plugins/godot-notification-scheduler) | 6.1 | 4.8 | [NotificationSchedulerPlugin-6.1](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/NotificationSchedulerPlugin-6.1) |
| | 6.0 | 4.7 | [NotificationSchedulerPlugin-6.0](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/NotificationSchedulerPlugin-6.0) |
| [Share](https://github.com/godot-mobile-plugins/godot-share) | 6.1 | 4.8 | [SharePlugin-6.1](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/SharePlugin-6.1) |
| | 6.0 | 4.7 | [SharePlugin-6.0](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/SharePlugin-6.0) |

On Godot 4.6, only godot-iap needs these files. The 4.6 versions of the other plugins already have a simulator library.

## How to use

1. Make a copy of your project.
2. Install the original plugin in the copy. Use the same version as in the table.
3. Close Godot. In Terminal, go to the folder of the copy and unzip our release there. This replaces the files of the plugin and keeps your other files:

   ```
   unzip -o ~/Downloads/SharePlugin-iOS-simulator-v6.0.zip
   ```

4. Export your game with a template for the arm64 simulator. The official Godot templates do not have one. You can use [godot-ios-simulator-templates](https://github.com/shipth-is/godot-ios-simulator-templates).

## Limits

- The simulator must be arm64, so these files do not work on Intel Macs.
- The Godot version must match the table.
- godot-iap needs iOS 17 or newer. Set the minimum iOS version in your export preset to 17.0.

We tested each release with a small GDScript game on iOS 26.4. We tested godot-iap only with Godot 4.7, and we did not test a purchase. We did not test C# games.

## What is different from the original plugin

Each zip has only the iOS libraries of the plugin and its licence. We build the simulator library from the original source code of the same version. We do not change the code.

The zips for godot-iap have no library for real devices, because its `.framework` folders can hold only one library. The other zips also have the original library for real devices.

## How to build

You need a Mac with Xcode. For all plugins except godot-iap, our releases use Xcode 26.1.1.

```
./build.sh SharePlugin 6.0
./check.sh SharePlugin 6.0
```

The zip is in `work/out/`. `check.sh` compares it with the original plugin.

godot-iap has its own scripts and needs Xcode 26.5 or newer. Our godot-iap releases use Xcode 26.5.

```
./build-godot-iap.sh 4.7.0
./check-godot-iap.sh 4.7.0
```

To add a plugin version, add a line to `plugins.txt`. If the plugin uses a new Godot version, also add a line to `godot-headers.txt`. For godot-iap, add a line to `godot-iap.txt`.

## Credits

godot-iap is by [hyodotdev](https://github.com/hyodotdev/openiap) and uses [SwiftGodot](https://github.com/migueldeicaza/SwiftGodot). The other plugins are by [Godot Mobile Plugins](https://github.com/godot-mobile-plugins). Thank you.

If you have a problem with a plugin on a real device, please report it in the repo of that plugin.

## Licence

The scripts in this repo have an MIT licence. See [LICENSE.txt](LICENSE.txt).

Each plugin has its own MIT licence. The licence is in each zip.
