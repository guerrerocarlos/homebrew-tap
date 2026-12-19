# Carlos Guerrero’s Homebrew tap

Use current Homebrew on macOS. Each command uses the shared public tap. Homebrew can add it automatically and ask you to trust the individual packages. Review the [formulae](Formula) and [casks](Casks) before approving.

### Storage Saver Studio

Apple Silicon, macOS 15 or later. Includes the editor, `sss-cli` and an Applications shortcut.

```sh
brew install guerrerocarlos/tap/storage-saver-studio && storage-saver-studio
```

### Drive Speed

Apple Silicon, macOS 14 or later. The first launch creates an Applications shortcut that follows upgrades.

```sh
brew install guerrerocarlos/tap/drive-speed && drive-speed
```

### Drive Viewer

Apple Silicon, macOS 14 or later. Includes the native disk usage map and an Applications shortcut.

```sh
brew install guerrerocarlos/tap/drive-viewer && drive-viewer
```

### iPhone Photos Backup

Apple Silicon, macOS 14 or later. Back up photos and videos from iPhones, cameras and drives.

```sh
brew install guerrerocarlos/tap/iphone-photo-backup && iphone-photo-backup
```

### Applications shortcuts

The commands above install one formula each and launch the app. On first launch each app adds a shortcut to `/Applications`, falling back to `~/Applications` if the shared folder isn’t writable. The shortcut follows Homebrew upgrades. Existing apps and shortcuts stay in place.

To restore a missing shortcut, run the launcher again and choose **Add to Applications** in the app menu. When uninstalling the formula, move the app-created shortcut to the Trash. If you installed a shortcut cask previously, keep it to manage the existing shortcut, including a custom `--appdir`. All four apps use ad hoc signatures and have no Apple notarization.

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

Keep your old tap until Homebrew has moved the installed packages. For a formula-only installation, skip the cask trust and reinstall steps. Review the new package definitions and trust only the items you use. For example, if you installed both Studio and its Applications shortcut, run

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

This repository owns the package definitions. The [release workflow](.github/workflows/releases.yml) checks public GitHub Releases twice an hour and can also run manually. It validates release checksums and GitHub asset digests, checks the Studio bottle, then tests changes on macOS before committing. Journal Daemon tracks its source branch directly. Run `python3 scripts/sync.py storage-saver-studio --verify` with GitHub CLI to recheck an existing pin. Other accepted project names are `drive-speed`, `iphone-photo-backup` and `NetSpeedMonitor`.
