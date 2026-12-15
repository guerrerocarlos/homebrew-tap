cask "storage-saver-studio-app" do
  # The formula owns the verified binary. This cask owns only the Finder shortcut.
  version "1.2.2"
  sha256 "b1665ba0082c2e7be18df5c91ac3509037b8ffc6e8cca34a1859d402c4cb77a7"

  url "https://github.com/guerrerocarlos/storage-saver-studio/releases/download/v#{version}/SHA256SUMS.txt"
  name "Storage Saver Studio"
  desc "Install Storage Saver Studio and add its icon to Applications"
  homepage "https://github.com/guerrerocarlos/storage-saver-studio"

  depends_on formula: "guerrerocarlos/tap/storage-saver-studio"
  depends_on macos: :sequoia
  depends_on arch: :arm64

  postflight_steps do
    # Check for a separate standalone copy before creating the default shortcut.
    if_path_exists "Storage Saver Studio.app", base: :appdir do
      unless_path_exists "Storage Saver Studio (Homebrew).app", base: :appdir do
        symlink "opt/storage-saver-studio/Storage Saver Studio.app", "Storage Saver Studio (Homebrew).app",
                source_base: :homebrew_prefix, target_base: :appdir, remove_on_uninstall: true, sudo: :if_needed
      end
    end
    unless_path_exists "Storage Saver Studio.app", base: :appdir do
      symlink "opt/storage-saver-studio/Storage Saver Studio.app", "Storage Saver Studio.app",
              source_base: :homebrew_prefix, target_base: :appdir, remove_on_uninstall: true, sudo: :if_needed
    end
  end

  caveats <<~EOS
    Open Storage Saver Studio in Applications or run storage-saver-studio.
    Existing apps are never replaced.
  EOS
end
