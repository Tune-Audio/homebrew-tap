# Homebrew Tap

Custom Homebrew tap for Tune Audio projects.

## Installation

```bash
brew tap tune-audio/tap
```

## Available Formulae

| Formula | Description |
|---------|-------------|
| `tune-server` | Multi-room music server with DLNA/UPnP, AirPlay, and streaming services |

### Tune Server

If Homebrew reports `Formulae found in multiple taps` and `brew tap` lists
`renesenses/tap`, remove the old tap before installing from Tune Audio:

```bash
brew untap renesenses/tap
brew install tune-audio/tap/tune-server
```

If Homebrew lists packages that would be removed, review that list before
confirming. For a fresh installation:

```bash
brew install tune-audio/tap/tune-server
brew services start tune-server
```

To update:

```bash
brew update && brew upgrade tune-audio/tap/tune-server
```

## Available Casks

| Cask | Description |
|------|-------------|
| `lanscan` | Fast, native macOS LAN scanner built with SwiftUI |

### LanScan

```bash
brew install --cask lanscan
```
