# APKRunner

APKRunner is an iOS SwiftUI front end for managing Android APK files and connecting to a separately hosted Android runtime.

## Important platform limitation

iOS cannot install or execute Android APK binaries. Importing an APK into APKRunner only stores and lists the file. To actually launch Android apps, a compatible Android emulator must run on a remote server or another supported host, and this iOS app must connect to that service. This repository does not claim to execute APKs locally.

## Starter features

- Import APK files with the iOS document picker.
- Keep imported APKs in the app's private Documents directory.
- List and remove imported packages.
- Dark SwiftUI interface and a runtime connection placeholder.

## Build

Open `APKRunner.xcodeproj` in Xcode 16 or newer, or generate it with XcodeGen using `project.yml`. Build for iOS 17+.

GitHub Actions builds the iOS simulator app. A device-installable IPA requires an Apple Developer signing certificate, provisioning profile, and team configuration.

## Remote runtime integration

A real APK launch feature requires a backend that provisions Android virtual devices, installs user-authorized APKs in an isolated environment, streams the display, and forwards touch/input events. Configure authentication, isolation, quotas, and cleanup before connecting real users.
