# UnbloatMyPhone

Turns off the preinstalled apps, tracking and extras people don't use on an Android phone, over
ADB. One app for Windows and Linux (C#, Avalonia) and a native Mac app (SwiftUI). `README.md`
says what it does and how to build each one.

Shared rules for how every project is laid out and named:
@~/.claude/project-layout.md

## Layout

- `src/UnbloatMyPhone/` the Windows and Linux app; its text is in `Localization/Strings.cs`.
- `macos/` the Mac app (SwiftPM, Sparkle). Its strings come from `Strings.cs`: `python3 tools/gen-mac-strings.py`.
- `windows/` and `linux/` package the C# app for each system, into their `build/` folders.
- `shared/catalog.json` the list of apps, used by both apps and fetched live from `main`: raise its `version` with each change.
- `helper/` the Java helper run on the phone; `ump-helper.dex` is committed (building it needs the Android SDK).
- `tools/` screenshots, string generators, test programs. `tools/snap.sh` takes the Mac app's pages (light and dark, a made-up device) after `macos/build-app.sh`.
- The Mac app uses my kits: AppShellKit (updates, language), ProcessKit (adb, fastboot), ArchiveKit, DownloadKit, AppTestKit.

## Build and check

- `dotnet build UnbloatMyPhone.slnx`, `windows/publish.sh`, `macos/build-app.sh`; the AppImage only on Linux.
- Release: bump `<Version>` in the csproj and push an annotated tag `vX.Y.Z`; GitHub Actions builds, signs and publishes everything.
