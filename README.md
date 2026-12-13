# Carlos Guerrero’s Homebrew tap

Use current Homebrew on macOS. Each command uses the shared public tap. Homebrew can add it automatically and ask you to trust the individual packages. Review the [formulae](Formula) and [casks](Casks) before approving.

### Storage Saver Studio

Apple Silicon, macOS 15 or later. Includes the editor, `sss-cli` and an Applications shortcut.

```sh
brew install guerrerocarlos/tap/storage-saver-studio guerrerocarlos/tap/storage-saver-studio-app
```

### Drive Speed

Apple Silicon, macOS 14 or later. Includes the benchmark and an Applications shortcut.

```sh
brew install guerrerocarlos/tap/drive-speed guerrerocarlos/tap/drive-speed-app
```

For both apps, the formula owns the binary and Terminal launcher. The companion cask manages the shortcut in `/Applications` or your chosen `--appdir`. Include both names on a first install so Homebrew can ask for each permission. The apps use ad hoc signing and have no Apple notarization.

### NetSpeedMonitor

```sh
brew install --cask guerrerocarlos/tap/netspeedmonitor
```

### Journal Daemon

Build from the public source with Swift. Follow the [project setup guide](https://guerrerocarlos.github.io/journal-daemon/) before starting the service.

```sh
brew install --HEAD --build-from-source guerrerocarlos/tap/journal-daemon
```

## Moving from an older tap

Run `brew tap guerrerocarlos/tap` first. Review and trust each installed item individually, for example `brew trust --formula guerrerocarlos/tap/storage-saver-studio` and `brew trust --cask guerrerocarlos/tap/storage-saver-studio-app`. Then run `brew update`. The former taps publish Homebrew migration mappings. If Homebrew missed the transition, reinstall the affected item by its new fully qualified name. Keep the source-build flags for Journal Daemon.

Check the installed package sources with `brew info` before removing any old tap. Avoid forced untaps, which can uninstall packages. Photo Lab was renamed to Storage Saver Studio. An existing Photo Lab installation can stay in place.

## Release maintenance

This repository owns the package definitions. The [release workflow](.github/workflows/releases.yml) checks public GitHub Releases twice an hour and can also run manually. It validates release checksums and GitHub asset digests, checks the Studio bottle, then tests changes on macOS before committing. Journal Daemon tracks its source branch directly. Run `python3 scripts/sync.py storage-saver-studio --verify` with GitHub CLI to recheck an existing pin. Other accepted project names are `drive-speed` and `NetSpeedMonitor`.
