# Changelog

## 1.2.3 - 2026-12-02

- Fix the Greeting card showing the placeholder when Windows has an account picture. The card now reads the registered picture for the current user and checks their account picture folders as a fallback.
- Click the avatar to reload it after changing your Windows account picture.
- Add widget screenshots to the English and Chinese READMEs.

## 1.2.2 - 2026-11-30

- Detect physical GPUs on load and refresh, match current adapter LUIDs, and display utilization in PCI order.
- Fit GPU names and usage values on single lines with a brand-colored shared progress bar.
- Use the original OPPO Sans 4.0 variable font with the vendor license notice.
- Show a built-in fallback icon when no Windows account picture is available.
- Generate installable Rainmeter packages and publish them alongside ZIP archives and SHA-256 checksums.

## 1.2.1 - 2026-10-09

- Updated the public IP lookup in the Network skin.

## 1.2.0 - 2026-10-08

### Added

- Automated release workflow triggered by `v*` tags.
- Automatic release notes generated from `CHANGELOG.md`.
- Added `.rmskin` package output alongside the ZIP package.

### Improved

- Unified all runtime skin files to UTF-16 LE with BOM.
- Added automatic encoding validation to the build.
- Refined local build commands with explicit development and release modes.
- Cleaned project layout by moving visualizer generation into `scripts/`.
- Consolidated installation, configuration, build, and release documentation.
- Matured the bilingual README for open-source presentation.

## 1.1.0 - 2026-10-08

### Added

- Open-source project structure with local build script and GitHub Actions workflow.
- Dynamic version injection for development and release builds.
- Bilingual README in English and Chinese.
- Complete metadata for every Rainmeter skin.

### Improved

- GPU usage aggregation now uses Windows `GPU Engine` samples grouped by adapter LUID and engine type.
- GPU progress bar scales proportionally when total usage exceeds 100%.

### Included

- NeoDesk System, Clock, Greeting, Network, and Visualizer skins.
- MiSans font family.
- English and Chinese language files.
