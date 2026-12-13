cask "drive-viewer-app" do
  # Stage only the release checksum manifest. The formula installs and verifies
  # the app, and the shortcut follows its stable opt path across upgrades.
  version "1.2.0"
  sha256 "32d133ddb6d64c2c0574d72337b36067d8365871f028e3b663ff91ffb031be6b"

  url "https://github.com/guerrerocarlos/homebrew-tap/releases/download/drive-viewer-v#{version}/SHA256SUMS.txt"
  name "Drive Viewer"
  desc "Install Drive Viewer and add its icon to Applications"
  homepage "https://carlosguerrero.com/app/drive-viewer"

  depends_on formula: "guerrerocarlos/tap/drive-viewer"
  depends_on macos: :sonoma
  depends_on arch: :arm64

  postflight_steps do
    unless_path_exists "Drive Viewer.app", base: :appdir do
      symlink "opt/drive-viewer/Drive Viewer.app", "Drive Viewer.app",
              source_base: :homebrew_prefix, target_base: :appdir,
              remove_on_uninstall: true, sudo: :if_needed
    end
  end

  caveats <<~EOS
    Open Drive Viewer in Applications or run drive-viewer in Terminal.
    Update with brew upgrade guerrerocarlos/tap/drive-viewer.
  EOS
end
