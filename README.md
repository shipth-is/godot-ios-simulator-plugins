# Godot iOS Simulator Plugins

Godot iOS plugins that also work in the iOS simulator on Apple silicon Macs.

Some plugins have no arm64 library for the simulator. On an Apple silicon Mac, the Xcode build stops with this error:

> While building for iOS Simulator, no library for this platform was found in '.../SharePlugin.xcframework'

[ShipThis](https://shipth.is/?ref=github_ios_simulator_plugins) uses these files to run Godot games in the simulator.

## Download

Download the release for your exact plugin version:

| Plugin | Version | Godot | Release |
|--------|---------|-------|---------|
| [AdMob](https://github.com/godot-mobile-plugins/godot-admob) | 7.0 | 4.7 | [AdmobPlugin-7.0](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/AdmobPlugin-7.0) |
| [In-App Review](https://github.com/godot-mobile-plugins/godot-inapp-review) | 5.4 | 4.8 | [InappReviewPlugin-5.4](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/InappReviewPlugin-5.4) |
| | 5.3 | 4.7 | [InappReviewPlugin-5.3](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/InappReviewPlugin-5.3) |
| [Notification Scheduler](https://github.com/godot-mobile-plugins/godot-notification-scheduler) | 6.1 | 4.8 | [NotificationSchedulerPlugin-6.1](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/NotificationSchedulerPlugin-6.1) |
| | 6.0 | 4.7 | [NotificationSchedulerPlugin-6.0](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/NotificationSchedulerPlugin-6.0) |
| [Share](https://github.com/godot-mobile-plugins/godot-share) | 6.1 | 4.8 | [SharePlugin-6.1](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/SharePlugin-6.1) |
| | 6.0 | 4.7 | [SharePlugin-6.0](https://github.com/shipth-is/godot-ios-simulator-plugins/releases/tag/SharePlugin-6.0) |

You do not need these files for Godot 4.6. The plugin versions for 4.6 already have a simulator library.

## How to use

1. Install the original plugin. Use the same version as in the table.
2. Close Godot. In Terminal, go to your project folder and unzip our release there. This replaces the files of the plugin and keeps your other files:

   ```
   unzip -o ~/Downloads/SharePlugin-iOS-simulator-v6.0.zip
   ```

3. Export your game with a template for the arm64 simulator. The official Godot templates do not have one. You can use [godot-ios-simulator-templates](https://github.com/shipth-is/godot-ios-simulator-templates).

> [!NOTE]
> We only add files for the simulator. The library for real devices is the same file as in the original plugin.

## Limits

- The simulator must be arm64, so these files do not work on Intel Macs.
- The Godot version must match the table.

We tested each release with a small GDScript game on iOS 26.4. We did not test C# games.

## What is different from the original plugin

Each zip has only the two `.xcframework` folders of the plugin (release and debug) and its licence. In each folder:

- `ios-arm64` is the library for real devices. It is the same file as in the original plugin.
- `ios-arm64-simulator` is the library for the simulator. We build it from the original source code of the same version. We do not change the code.

## How to build

You need a Mac with Xcode. Our releases use Xcode 26.1.1.

```
./build.sh SharePlugin 6.0
./check.sh SharePlugin 6.0
```

The zip is in `work/out/`. `check.sh` compares it with the original plugin.

To add a plugin version, add a line to `plugins.txt`. If the plugin uses a new Godot version, also add a line to `godot-headers.txt`.

## Credits

The plugins are by [Godot Mobile Plugins](https://github.com/godot-mobile-plugins). Thank you.

If you have a problem with a plugin on a real device, please report it in the repo of that plugin.

## Licence

Each plugin has an MIT licence. The licence is in each zip.
