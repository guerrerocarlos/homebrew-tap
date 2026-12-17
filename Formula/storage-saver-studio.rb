class StorageSaverStudio < Formula
  desc "Native macOS RAW editor and JPEG/AVIF HDR photo lab"
  homepage "https://github.com/guerrerocarlos/storage-saver-studio"
  url "https://github.com/guerrerocarlos/storage-saver-studio/releases/download/v1.3.0/StorageSaverStudio-1.3.0-macos-arm64.tar.gz"
  version "1.3.0"
  sha256 "80af16cb7d559c3b7da031a10290bb66fb41ecd96922265e05cc8f2cd2cfa02d"
  version_scheme 1

  bottle do
    root_url "https://github.com/guerrerocarlos/storage-saver-studio/releases/download/v1.3.0"
    sha256 cellar: :any, arm64_sequoia: "3124256624017cc46675db863ef5174e652d14b2afb44fc808970563493b45ff"
  end

  depends_on macos: :sequoia

  stable do
    depends_on arch: :arm64
  end

  head do
    url "https://github.com/guerrerocarlos/storage-saver-studio.git", branch: "main"
    depends_on "cmake" => :build
    depends_on "pkgconf" => :build
    depends_on "jpeg-turbo"
    depends_on "libavif"
    depends_on "libraw"

    resource "libultrahdr" do
      url "https://codeload.github.com/google/libultrahdr/tar.gz/e5f5a022fe96fc4dc2ee35c19f733a50df807abe"
      sha256 "5a7b6347a4a32c6936b81392cd6394250649380202f86c8214042aa645cc385c"
    end
  end

  def install
    if build.head?
      build_from_source
    else
      # Homebrew may descend into the sole app bundle when staging the release archive.
      contents = (buildpath/"Contents").directory? ? buildpath/"Contents" : buildpath/"Storage Saver Studio.app/Contents"
      (prefix/"Storage Saver Studio.app").install contents
    end

    (bin/"storage-saver-studio").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/Storage Saver Studio.app" "$@"
    SH
    (bin/"sss-cli").write <<~SH
      #!/bin/bash
      exec "#{opt_prefix}/Storage Saver Studio.app/Contents/MacOS/storage-saver-studio-cli" "$@"
    SH
    (bin/"storage-saver-studio-cli").write <<~SH
      #!/bin/bash
      exec "#{opt_prefix}/Storage Saver Studio.app/Contents/MacOS/storage-saver-studio-cli" "$@"
    SH
  end

  def caveats
    <<~EOS
      Run storage-saver-studio to open Studio and create the Applications shortcut.
      Restore it with Storage Saver Studio → Add to Applications.
      When uninstalling, move the app-created shortcut to the Trash.
    EOS
  end

  # Homebrew's Mach-O fixups may invalidate the build-time signatures.
  # Sign the bundled native libraries and executables after installation.
  def post_install
    app = prefix/"Storage Saver Studio.app"
    (app/"Contents/Frameworks").glob("*.dylib").each do |library|
      system "/usr/bin/codesign", "--force", "--sign", "-", library
    end
    %w[StorageSaverStudio storage-saver-studio-cli].each do |executable|
      system "/usr/bin/codesign", "--force", "--sign", "-", app/"Contents/MacOS"/executable
    end
    system "/usr/bin/codesign", "--force", "--sign", "-", app
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
  end

  test do
    assert_predicate prefix/"Storage Saver Studio.app/Contents/Resources/AppIcon.icns", :file?
    assert_predicate bin/"storage-saver-studio", :executable?
    assert_match "Usage: storage-saver-studio-cli", shell_output("#{bin}/storage-saver-studio-cli --help")
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", prefix/"Storage Saver Studio.app"
  end

  private

  def build_from_source
    resource("libultrahdr").stage(buildpath/".deps/libultrahdr")
    jpeg = Formula["jpeg-turbo"].opt_prefix
    avif = Formula["libavif"].opt_prefix
    raw = Formula["libraw"].opt_prefix
    ENV["PHOTO_LAB_LIBRAW_PREFIX"] = raw
    ENV["PHOTO_LAB_JPEG_PREFIX"] = jpeg
    ENV["PHOTO_LAB_AVIF_PREFIX"] = avif
    ENV["PHOTO_LAB_HOMEBREW_PREFIX"] = HOMEBREW_PREFIX
    system "cmake", "-S", ".deps/libultrahdr", "-B", ".deps/build",
                    "-DCMAKE_BUILD_TYPE=Release",
                    "-DCMAKE_PREFIX_PATH=#{jpeg};#{avif}",
                    "-DUHDR_BUILD_DEPS=OFF",
                    "-DUHDR_BUILD_EXAMPLES=OFF",
                    "-DUHDR_BUILD_TESTS=OFF",
                    "-DUHDR_ENABLE_GLES=OFF",
                    "-DUHDR_ENABLE_HEIF=OFF",
                    "-DUHDR_WRITE_ISO=ON",
                    "-DUHDR_WRITE_XMP=ON"
    system "cmake", "--build", ".deps/build", "--parallel", ENV.make_jobs.to_s
    system "/bin/bash", "macos-photo-lab/build.sh", prefix/"Storage Saver Studio.app"
  end
end
