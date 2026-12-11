# Mole Desk

A native macOS SwiftUI front end for the Mole command line tool. The app detects existing Homebrew and user-prefix installations and streams stdout/stderr into the progress panel.

## Build

Run `./build.sh`. It creates a universal `outputs/MoleDesk.app` for Apple Silicon and Intel Macs. By default the app gets an ad-hoc signature with its bundle identifier. If you have an Apple Developer ID Application certificate installed, set `MOLEDESK_SIGNING_IDENTITY` to that certificate's name before building; a stable Developer ID signature lets macOS recognize the app across releases.

Run `./make_installer.sh` to create `outputs/MoleDesk-1.0.zip`; where macOS disk-image creation is available, it also creates `outputs/MoleDesk-1.0.dmg`. To install the ZIP, expand it on the other Mac and drag `Mole Desk.app` to Applications. To install the DMG, open it and drag the app to Applications. This build is not signed or notarized. If Gatekeeper blocks the first launch, close the warning, then open **System Settings > Privacy & Security**, scroll to **Security**, choose **Open Anyway** next to Mole Desk, and confirm **Open**. The same instructions are included in `Cài đặt.txt` and the app's **Không mở được app?** help link. Only override this warning for an app obtained from a source you trust. See [Apple's instructions](https://support.apple.com/en-us/102445). The app needs an Internet connection to install Mole when it is missing.
Run `./make_installer.sh` to create `outputs/MoleDesk-1.0.zip`; where macOS disk-image creation is available, it also creates `outputs/MoleDesk-1.0.dmg`. To install the ZIP, expand it on the other Mac and drag `Mole Desk.app` to Applications. To install the DMG, open it and drag the app to Applications. This build is not notarized. If Gatekeeper blocks the first launch, close the warning, then open **System Settings > Privacy & Security**, scroll to **Security**, choose **Open Anyway** next to Mole Desk, and confirm **Open**. The same instructions are included in `Cài đặt.txt` and the app's **Không mở được app?** help link. Only override this warning for an app obtained from a source you trust. See [Apple's instructions](https://support.apple.com/en-us/102445). The app needs an Internet connection to install Mole when it is missing.

Mole scans app support files and caches while cleaning, which can trigger macOS's protected app-data prompt. macOS doesn't let an app grant itself Full Disk Access. For ongoing access, add Mole Desk under **System Settings > Privacy & Security > Full Disk Access**, enable it, and restart the app. On macOS versions that show **System & App Protection Override**, make sure Mole Desk isn't set to **Ask Every Time**. Full Disk Access grants broad file access, so enable it only if you trust this build. Apple notes that disk-management utilities with Full Disk Access don't receive additional prompts when accessing protected files.

## Code layout

- `Sources/MoleCore` contains the command catalog and shared domain models.
- `Sources/MoleDesk/App` contains the app entry point.
- `Sources/MoleDesk/Models` contains view state, command execution, and output parsing in separate files.
- `Sources/MoleDesk/Views` contains the dashboard and reusable screen panels.
- `Sources/MoleDesk/Theme` contains the board palette and circuit backdrop.
- `Tools` contains the vector app-icon source and icon-bundle builder.

The Swift package has separate `MoleCore` and `MoleDesk` targets. Keep changes to Mole process execution in `MoleModelExecution.swift`, output decoding in `MoleModelOutput.swift`, and screen components in their matching view files.

## Use

Open `outputs/MoleDesk.app`. If Mole is missing, choose **Cài Mole** in the sidebar. The app prefers `brew install mole` when Homebrew exists. Without Homebrew, it downloads and runs the official `tw93/Mole` installer into `~/.local/bin`, so Homebrew and administrator access are not required. The app asks before starting installation.

Cleanup and maintenance actions start in dry-run mode. Turn dry-run off to apply a change; Mole actions that can alter files ask for confirmation first. Analyze accepts an optional folder path. The app shows the command output live and supports copying it.

The Uninstall view loads Mole's installed-app list. Each row links to the app in Finder and has a per-app preview action. After previewing, use **Gỡ thật** for that app and confirm the removal.

The app detects Mole in common Homebrew and user install locations.
