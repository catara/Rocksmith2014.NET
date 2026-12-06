# Rocksmith2014.NET — macOS Apple Silicon Build & Workflow Guide

* **Build Script:** `build-macos.sh` (`b0.1.24.2026-12-06_22:45:19`)
* **Author:** `Gemini.appNOv27&catara`
* **Build Version Format:** `b0.1.<buildcounter>.<date&time>`
* **Target Hardware & OS:** Apple Silicon (`arm64`) running **macOS 27.2 / 27.2.1**

---

## 1. Purpose of This Fork & Setup
- to streamline a little the build process (e.g. include info on Tab/Package creation process; quick reconvert to open source format)

This fork builds **Rocksmith2014.NET**—focusing on **DLC Builder** and its core libraries (`Rocksmith2014.Common`, `Rocksmith2014.PSARC`, `Rocksmith2014.DLCProject`, and `Rocksmith2014.Audio`)—natively on Apple Silicon (`osx-arm64`).

* **Native Apple Silicon (`osx-arm64`) Execution:** Compiles natively for `osx-arm64` and removes dependencies on `x86_64` / Rosetta 2 components.
* **Runs on .NET 11 (`net11.0`):** Uses `DOTNET_ROLL_FORWARD=LatestMajor` and `--roll-forward LatestMajor` so `.NET 11` runs cleanly without requiring `.NET 10`.
* **DLC Builder Workflow:** Streamlines native `.app` bundle creation, `ww2ogg` / `revorb` audio conversion, and `cdlc_meta.ini` metadata carry-over ifrom **Editor on Fire (EoF) into `toolkit.version` (`Package Comment:`). Additionally it allows calling external tools for conversion to open source non rocksmith containers (i.e. https://github.com/catara/psarc2feedpak/releases/tag/initial)

---

## 2. Target Environment

| Component | Specification |
| :--- | :--- |
| **CPU / Architecture** | Apple Silicon (`arm64`) |
| **Operating System** | macOS 27.2 / 27.2.1 |
| **Target RID & TFM** | `osx-arm64` / `net11.0` |
| **.NET SDK** | .NET SDK 11.0.100 (`DOTNET_ROLL_FORWARD=LatestMajor`) |

---

## 3. Quick Start

    cd /Users/ladmin/Rocksmith2014.NET
    chmod +x build-macos.sh
    ./build-macos.sh
    ./build-macos.sh --run

---

## 4. Version Control & Functional Changes

* **`b0.1.1` (Initial macOS Fork & Build Script):** Created `build-macos.sh` (`v1.0.0`) and `MACOS_BUILD_AND_WORKFLOW.md` targeting `osx-arm64` on macOS 27.2.
* **`b0.1.2` (.NET 11 Roll-Forward & About Attribution):** Added `DOTNET_ROLL_FORWARD=LatestMajor` and `--roll-forward LatestMajor` launch support, removed `x86_64` / Rosetta 2 dependencies, and added fork attribution (`Fork based on latest Nov 2027, includes minor improvements from catara.`) to the About dialog / `en.json`.
* **`b0.1.3` (Metadata Editor & Compatibility):** Updated `samples/DLCBuilder/Modals/AdditionalMetaDataEditor.fs` for `cdlc_meta.ini` entries and fixed build compatibility items (`Magick.NET-Q8-AnyCPU`, UTF-8 BOM handling).
* **`b0.1.4` (Native Audio Helpers & `.app` Bundle):** Built native `osx-arm64` `ww2ogg` and `revorb` binaries into `Tools/` alongside codebook files, and added `DLCBuilder.app` (`Contents/MacOS`, `Contents/Info.plist`, `Contents/Resources`) generation to `build-macos.sh`.
* **`b0.1.5` (`toolkit.version` `Package Comment:` Metadata Carry-Over):** Updated `tryGetCdlcMetaComment` and `toolkitEntry` in `src/Rocksmith2014.DLCProject/PackageBuilder.fs` so `Package Comment:` carries over `cdlc_meta.ini` values and field schema separated by `;` before `.psarc` serialization, and stamps the active `b0.1.<buildcounter>.<date&time>` tag into `Toolkit version:` and the About window.

---

## 5. Automated Build Log (`b0.1.<buildcounter>.<date&time>`)

| Build Version | Timestamp | Target (Config) | Notes |
| :--- | :--- | :--- | :--- |
| `b0.1.1.2026-12-06_03:13:37` | 2026-12-06 03:13 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.2.2026-12-06_03:26:55` | 2026-12-06 03:26 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.3.2026-12-06_03:31:12` | 2026-12-06 03:31 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.4.2026-12-06_03:31:31` | 2026-12-06 03:31 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.5.2026-12-06_03:34:37` | 2026-12-06 03:34 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.6.2026-12-06_03:52:22` | 2026-12-06 03:52 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.7.2026-12-06_03:52:48` | 2026-12-06 03:52 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.8.2026-12-06_05:43:51` | 2026-12-06 05:43 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.9.2026-12-06_05:48:17` | 2026-12-06 05:48 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.10.2026-12-06_20:58:24` | 2026-12-06 20:58 | osx-arm64 (Release) | Automated build via build-macos.sh |
*   **v0.1.5.2026-12-06_macos-app-bundle** — Updated `build-macos.sh` to wrap published `osx-arm64` output in a standard `DLCBuilder.app` bundle (`Contents/MacOS`, `Contents/Resources`, `Contents/Info.plist` with `LSEnvironment` `DOTNET_ROLL_FORWARD=LatestMajor`) and launch via `open -a`[span_5](start_span)[span_5](end_span).
*   **v0.1.6.2026-12-06_psarc-metadata-separator** — Updated `tryGetCdlcMetaComment` in `src/Rocksmith2014.DLCProject/PackageBuilder.fs` to join `cdlc_meta.ini` entries cleanly with `;` inside `toolkit.version` `Package Comment:`[span_6](start_span)[span_6](end_span).
*   **v0.1.7.2026-12-06_about-dialog-fork-link** — Cleaned `AboutDisclaimer` in `samples/DLCBuilder/i18n/en.json` to retain only the latest `Build:` entry, added a clickable blue `Fork: https://github.com/catara/Rocksmith2014.NET` link in `samples/DLCBuilder/Modals/AboutMessage.fs`, and removed duplicate plain-text fork URL text.
*   **v0.1.8.2026-12-06_21:09:57_arm64-audit-and-adhoc-signing** — Commented fork edits in `AboutMessage.fs` and `PackageBuilder.fs`, added `file` `arm64`-only (zero `x86_64`/Rosetta) verification and `codesign --force --deep --sign -` ad-hoc bundle signing to `build-macos.sh`, and synced `MACOS_BUILD_AND_WORKFLOW.md`.
| `b0.1.11.2026-12-06_21:09:58` | 2026-12-06 21:09 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.12.2026-12-06_21:13:53` | 2026-12-06 21:13 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.13.2026-12-06_21:17:01` | 2026-12-06 21:17 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.14.2026-12-06_21:19:07` | 2026-12-06 21:19 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.15.2026-12-06_21:20:01` | 2026-12-06 21:20 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.16.2026-12-06_21:23:21` | 2026-12-06 21:23 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.17.2026-12-06_22:11:01` | 2026-12-06 22:11 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.18.2026-12-06_22:21:56` | 2026-12-06 22:21 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.19.2026-12-06_22:25:03` | 2026-12-06 22:25 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.20.2026-12-06_22:28:54` | 2026-12-06 22:28 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.21.2026-12-06_22:30:21` | 2026-12-06 22:30 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.22.2026-12-06_22:40:24` | 2026-12-06 22:40 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.23.2026-12-06_22:43:45` | 2026-12-06 22:43 | osx-arm64 (Release) | Automated build via build-macos.sh |
| `b0.1.24.2026-12-06_22:45:19` | 2026-12-06 22:45 | osx-arm64 (Release) | Automated build via build-macos.sh |

- **v0.1.5.2026-12-06_22:49:26** — Added `-i` / `--input` and positional `.psarc` auto-load support in `psarc2feedpak/gui.py` (rebuilt into `/Applications/psarc2feedpak.app`), updated `convertToFeedpakIfEnabled` in `samples/DLCBuilder.Domain/Building/ReleasePackageBuilder.fs` to pass `--args -i <psarcPath>` without touching the clipboard, and enabled `AutoConvertToFeedpak` in `~/.rs2-dlcbuilder/config.json`.
