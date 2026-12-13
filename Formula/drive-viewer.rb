class DriveViewer < Formula
  desc "Explore disk usage with an interactive map of files and folders"
  homepage "https://carlosguerrero.com/app/drive-viewer"
  url "https://github.com/guerrerocarlos/homebrew-tap/releases/download/drive-viewer-v1.4.0/DriveViewer-1.4.0-macos-arm64.tar.gz"
  version "1.4.0"
  sha256 "64676c56423458f9c779f35006211307eafef5d6c8c3237ba3fd4d01c9606634"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    # Homebrew may enter the only directory in the archive when staging it.
    contents = (buildpath/"Contents").directory? ? buildpath/"Contents" : buildpath/"Drive Viewer.app/Contents"
    (prefix/"Drive Viewer.app").install contents
    (bin/"drive-viewer").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/Drive Viewer.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Run drive-viewer to launch the app.
      To add the Applications icon, install the companion cask once:
        brew install --cask guerrerocarlos/tap/drive-viewer-app
      Quit Drive Viewer before updating with brew upgrade #{full_name}.
    EOS
  end

  test do
    app = prefix/"Drive Viewer.app"
    assert_predicate bin/"drive-viewer", :executable?
    assert_predicate app/"Contents/MacOS/DriveViewer", :executable?
    assert_equal version.to_s, shell_output("/usr/bin/plutil -extract CFBundleShortVersionString raw '#{app}/Contents/Info.plist'").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
  end
end
