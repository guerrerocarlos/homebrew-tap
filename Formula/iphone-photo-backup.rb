class IphonePhotoBackup < Formula
  desc "Back up photos and videos from iPhones, cameras and drives"
  homepage "https://github.com/guerrerocarlos/iphone-photo-backup"
  url "https://github.com/guerrerocarlos/iphone-photo-backup/releases/download/v1.0.10/iPhonePhotosBackup-1.0.10-macos-arm64.tar.gz"
  version "1.0.10"
  sha256 "121312860db6a22d2fb0420121aa94f862634e53a6d299862b71e6891cc88ccc"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  # Rewriting the bundled AFC library IDs invalidates the app signature.
  preserve_rpath

  def install
    # Homebrew may enter the only directory in the archive when staging it.
    contents = (buildpath/"Contents").directory? ? buildpath/"Contents" : buildpath/"iPhone Photos Backup.app/Contents"
    (prefix/"iPhone Photos Backup.app").install contents
    (bin/"iphone-photo-backup").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/iPhone Photos Backup.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Run iphone-photo-backup to open iPhone Photos Backup and create the Applications shortcut.
      Restore it with iPhone Photos Backup → Add to Applications.
      When uninstalling, move the app-created shortcut to the Trash.
      Quit iPhone Photos Backup before updating with brew upgrade #{full_name}.
    EOS
  end

  test do
    app = prefix/"iPhone Photos Backup.app"
    assert_predicate bin/"iphone-photo-backup", :executable?
    assert_predicate app/"Contents/MacOS/iPhonePhotosBackup", :executable?
    assert_equal version.to_s, shell_output("/usr/bin/plutil -extract CFBundleShortVersionString raw '#{app}/Contents/Info.plist'").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
  end
end
