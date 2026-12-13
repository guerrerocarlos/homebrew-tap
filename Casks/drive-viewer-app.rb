cask "drive-viewer-app" do
  # Stage only the release checksum manifest. The formula installs and verifies
  # the app, and the shortcut follows its stable opt path across upgrades.
  version "1.3.1"
  sha256 "f325c38be8e39a9d70d9388d7102a96b8375e760037cee94a2ae20ef91f60989"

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
