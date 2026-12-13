cask "drive-speed-app" do
  # Stage only the release checksum manifest. The formula installs and verifies
  # the app, and the shortcut follows its stable opt path across upgrades.
  version "1.2.1"
  sha256 "8162d8486004d4375f7836b2a8510dfd76a0313884dfdbcc8e88f48c4e1dc903"

  url "https://github.com/guerrerocarlos/drive-speed/releases/download/v#{version}/SHA256SUMS.txt"
  name "Drive Speed"
  desc "Install Drive Speed and add its icon to Applications"
  homepage "https://github.com/guerrerocarlos/drive-speed"

  depends_on formula: "guerrerocarlos/tap/drive-speed"
  depends_on macos: :sonoma
  depends_on arch: :arm64

  postflight_steps do
    unless_path_exists "Drive Speed.app", base: :appdir do
      symlink "opt/drive-speed/Drive Speed.app", "Drive Speed.app",
              source_base: :homebrew_prefix, target_base: :appdir,
              remove_on_uninstall: true, sudo: :if_needed
    end
  end

  caveats <<~EOS
    Open Drive Speed in Applications or run drive-speed in Terminal.
    Update with Drive Speed → Check for Updates… or brew upgrade guerrerocarlos/tap/drive-speed.
  EOS
end
