class DriveSpeed < Formula
  desc "Measure sequential drive read and write speeds on macOS"
  homepage "https://github.com/guerrerocarlos/drive-speed"
  url "https://github.com/guerrerocarlos/drive-speed/releases/download/v1.2.1/DriveSpeed-1.2.1-macos-arm64.tar.gz"
  version "1.2.1"
  sha256 "66030afca72baf8668492b211096ba82add77ef328d125ece4d2b480861485ba"
  # Make the stable package supersede installations of the old HEAD-only formula.
  version_scheme 1

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    # Homebrew may enter the only directory in the archive when staging it.
    contents = (buildpath/"Contents").directory? ? buildpath/"Contents" : buildpath/"Drive Speed.app/Contents"
    (prefix/"Drive Speed.app").install contents
    (bin/"drive-speed").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/Drive Speed.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Run drive-speed to launch the app and add its Applications shortcut.
      To restore the shortcut, choose Drive Speed → Add to Applications.
      When uninstalling, move the app-created shortcut to the Trash.
      Quit Drive Speed before updating with brew upgrade #{full_name}.
    EOS
  end

  test do
    app = prefix/"Drive Speed.app"
    assert_predicate bin/"drive-speed", :executable?
    assert_predicate app/"Contents/MacOS/DriveSpeed", :executable?
    assert_equal version.to_s, shell_output("/usr/bin/plutil -extract CFBundleShortVersionString raw '#{app}/Contents/Info.plist'").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
  end
end
