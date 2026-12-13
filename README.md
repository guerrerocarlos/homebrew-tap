# Carlos Guerrero’s Homebrew tap

Use current Homebrew on macOS. Each command uses the shared public tap. Homebrew can add it automatically and ask you to trust the individual packages. Review the [formulae](Formula) and [casks](Casks) before approving.

### Storage Saver Studio

Apple Silicon, macOS 15 or later. Includes the editor, `sss-cli` and an Applications shortcut.

```sh
brew install guerrerocarlos/tap/storage-saver-studio guerrerocarlos/tap/storage-saver-studio-app
```

### Drive Speed

Apple Silicon, macOS 14 or later. The first launch creates an Applications shortcut that follows upgrades.

```sh
brew install guerrerocarlos/tap/drive-speed && drive-speed
```

Drive Speed uses `/Applications` or, if it can’t write there, `~/Applications`. The app leaves existing shortcuts and apps in place. To restore the icon, choose **Drive Speed → Add to Applications**. When uninstalling the formula, move the app-created shortcut to the Trash. If you already installed the companion cask, keep it to manage your existing shortcut.

### Drive Viewer

Apple Silicon, macOS 14 or later. Includes the native disk usage map and an Applications shortcut.

```sh
brew install guerrerocarlos/tap/drive-viewer guerrerocarlos/tap/drive-viewer-app
```

For all three apps, the formula owns the binary and Terminal launcher. For Drive Viewer and Storage Saver Studio, the companion cask manages the shortcut in `/Applications` or your chosen `--appdir`. Include both names on a first install so Homebrew can ask for each permission. The apps use ad hoc signing and have no Apple notarization.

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

Keep your old tap until Homebrew has moved the installed packages. Review the new package definitions and trust only the items you use. For example, if you installed both Studio and its Applications shortcut, run

```sh
brew tap guerrerocarlos/tap
brew trust --formula guerrerocarlos/tap/storage-saver-studio
brew trust --cask guerrerocarlos/tap/storage-saver-studio-app
brew update
```

The old taps publish migration mappings that Homebrew reads during the update. If Homebrew already updated and skipped the shortcut because the new cask was untrusted, run the trust commands above and then repair just the shortcut.

```sh
brew reinstall --cask guerrerocarlos/tap/storage-saver-studio-app
```

- For Drive Speed, substitute `drive-speed` and `drive-speed-app`. Skip the cask steps if you only installed the formula.
- For Journal Daemon, use `brew trust --formula guerrerocarlos/tap/journal-daemon` before updating. Keep the source-build flags if you reinstall it.
- NetSpeedMonitor already uses the shared tap if you installed it from `guerrerocarlos/tap`.
- An older Photo Lab installation can stay in place. Studio has a separate package name.

Check the package sources with `brew info` and open the app from Applications. Once Studio and its shortcut use the shared tap, you can run `brew untap guerrerocarlos/storage-saver-studio`. If Homebrew reports that a package still needs an old tap, keep that tap and check the package before proceeding. Avoid forced untaps.

## Release maintenance

This repository owns the package definitions. The [release workflow](.github/workflows/releases.yml) checks public GitHub Releases twice an hour and can also run manually. It validates release checksums and GitHub asset digests, checks the Studio bottle, then tests changes on macOS before committing. Journal Daemon tracks its source branch directly. Run `python3 scripts/sync.py storage-saver-studio --verify` with GitHub CLI to recheck an existing pin. Other accepted project names are `drive-speed` and `NetSpeedMonitor`.
