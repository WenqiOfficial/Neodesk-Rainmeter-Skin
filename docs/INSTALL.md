# Install

## Requirements

- Windows 10 1709 or newer.
- Rainmeter 4.5 or newer.
- No third-party Rainmeter plugins are required.

## Install Rainmeter

Download and install Rainmeter from:

```text
https://www.rainmeter.net/
```

## Install NeoDesk

Download `NeoDesk_<version>.rmskin`, then double-click it to install the skin with Rainmeter.

If you prefer manual installation, extract the `NeoDesk` folder from the ZIP package into your Rainmeter `Skins` directory.

Both release packages include OPPO Sans 4.0. When installing from a Git checkout, run `.\scripts\prepare-font.ps1` in the repository before copying the source skin.

A typical path is:

```text
C:\Users\<user>\Documents\Rainmeter\Skins\
```

After extraction you should have:

```text
...\Rainmeter\Skins\NeoDesk\
```

## Enable the skins

Right-click the Rainmeter tray icon and choose **Refresh all**.

Open the Rainmeter manager and enable the layouts you want:

- `NeoDesk\Clock`
- `NeoDesk\Greeting`
- `NeoDesk\Network`
- `NeoDesk\System`
- `NeoDesk\Visualizer`
- `NeoDesk\Visualizer_L`
- `NeoDesk\Visualizer_R`

## Configure

User settings live in:

```text
NeoDesk\@Resources\Theme\Settings.inc
```

### Language

```ini
Language=Chinese
```

Supported values are `Chinese` and `English`.

### Visualizer reflection

```ini
HideVizReflection=0
```

- `0` shows the reflection.
- `1` hides the reflection.

Save the file and refresh Rainmeter.

### GPU display

The System skin discovers physical GPUs when it loads or refreshes. It displays their model names and utilization in PCI order, with a shared bar colored by brand. Refresh the System skin after changing the hardware.
