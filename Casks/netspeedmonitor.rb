cask "netspeedmonitor" do
  version "1.260410.8"
  sha256 "4907b90d3a4a932f60e35a9c76122aa74198aaf509a34c842ac80340ba91104c"

  url "https://github.com/guerrerocarlos/NetSpeedMonitor/releases/download/v1.260410.8/NetSpeedMonitor.zip"
  name "NetSpeed Monitor"
  desc "macOS menu bar application that displays real-time network upload/download speeds"
  homepage "https://github.com/guerrerocarlos/NetSpeedMonitor"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates false
  depends_on macos: ">= :sonoma"

  app "NetSpeedMonitor.app"

  zap trash: [
    "~/Library/Preferences/com.r3js.netspeedmonitor.plist",
    "~/Library/Saved Application State/com.r3js.netspeedmonitor.savedState",
  ]
end
