<p align="center">
  <img src="screenvan-icon.png" alt="ScreenVan app icon" width="160">
</p>

# ScreenVan

A SwiftUI iPhone and iPad client for viewing and controlling a Mac through
macOS Screen Sharing. Requires iOS/iPadOS 18 or later.

## Run

1. On the Mac you want to control, enable **System Settings > General >
   Sharing > Screen Sharing** and allow your Mac account access.
2. Open `ScreenVan.xcodeproj` in Xcode. Select a development team
   and, if necessary, change the bundle identifier for your device.
3. Run on an iPhone or iPad. Add the Mac's hostname or IP address, port
   (normally 5900), and Mac account username. Select it and enter the Mac
   account password to connect.

ScreenVan requests a virtual display sized to your device by default on
supported Macs. Turn off **Match Device Display** before connecting to use the
Mac's existing display instead. When the Mac reports multiple displays, use
**Display > Switch Display** in the remote session's menu to switch between
them. Physical-display switching is unavailable in virtual-display mode.

The app saves computer details locally, but does not save passwords. Touch,
keyboard, and desktop rendering are provided by the MIT-licensed
[rootshellVNC](https://github.com/kitknox/rootshell-vnc) package. Its
connection protocol and authentication compatibility depend on the target
Mac and its configuration. Use a trusted network or VPN; do not expose
Screen Sharing directly to the internet.

Tap the info button in the app to view bundled open-source licenses and notices.
Review the notices when updating dependencies or preparing a release.

## License

ScreenVan is released under the [MIT License](LICENSE). Third-party licenses
are listed in `ScreenSharingFree/Licenses` and in the app's About screen.

The Xcode project is generated from `project.yml` with `xcodegen generate`.
