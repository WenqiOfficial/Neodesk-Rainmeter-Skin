# Build

## Local build

### Development build

```powershell
.\build.ps1
```

This generates a development version such as `dev+202610082045`.

### Release build

```powershell
.\build.ps1 -Release 1.2.3
```

This generates the ZIP and RMSKIN packages for version 1.2.3.

The output is written to:

```text
dist\NeoDesk_<version>.zip
dist\NeoDesk_<version>.zip.sha256
dist\NeoDesk_<version>.rmskin
dist\NeoDesk_<version>.rmskin.sha256
```

The ZIP contains the `NeoDesk` folder for manual installation. The RMSKIN contains `RMSKIN.ini`, `Skins/NeoDesk/`, and the footer required by Rainmeter's Skin Installer.

## What the build does

1. Resolves the version.
2. Copies `NeoDesk` into a staging directory.
3. Copies the bilingual README, `LICENSE`, `CHANGELOG.md`, and the `docs` folder into the package.
4. Writes the version into `@Resources\Theme\Version.inc`.
5. Writes the version into each skin's `[Metadata] Version=` field.
6. Creates the zip package.
7. Creates the `.rmskin` package.
8. Creates SHA-256 checksum files for both packages.

The build stages OPPO Sans 4.0 from a verified local copy or downloads it from ColorOS when needed. It checks the original font and license notice against their SHA-256 hashes before packaging. A clean checkout needs network access for that download.

For direct development with the source skin, run `.\scripts\prepare-font.ps1` to place the official font in `NeoDesk\@Resources\Fonts`. Git ignores the local TTF. The ZIP and RMSKIN include the font and copyright notice.

The staging step excludes the old MiSans font files and fallback avatar if present in a local checkout.

## Versioning

- Development builds use `dev+yyyyMMddHHmm`.
- Local release builds use the value passed to `-Release`.
- GitHub release builds use the tag name, with the leading `v` removed.

## Encoding

All runtime skin files under `NeoDesk\` use UTF-16 LE with BOM.

`scripts\check-encoding.ps1` validates every `.ini`, `.inc`, `.txt`, and `.lua` file before packaging.

## Continuous integration

### Build workflow

`build.yml` runs on pushes to `main` and pull requests. It builds a development package and uploads it as an artifact.

### Release workflow

`release.yml` runs only when a tag matching `v*` is pushed.

```powershell
git tag -a v1.2.3 -m "Release NeoDesk 1.2.3"
git push origin v1.2.3
```

The workflow will:

1. Resolve `v1.2.3` to `1.2.3`.
2. Build the skin package.
3. Generate release notes from `CHANGELOG.md`.
4. Create a GitHub release.
5. Attach the zip, `.rmskin`, and checksum files.

Before tagging a release, add a matching section to `CHANGELOG.md`.
