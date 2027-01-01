cask "deploy-center" do
  version "0.21.1"
  sha256 "f53afae4f65ab179225d71dcfb790c81a59af4ec03217e647b1228dbabfea142"

  url "https://github.com/Pschmetzer/deploy-center-app/releases/download/v#{version}/DeployCenter-#{version}-universal.zip"
  name "Deploy Center"
  desc "Turn off Git auto-deploy on Vercel, Render and more, and deploy by hand"
  homepage "https://deploycenter.app/"

  livecheck do
    url "https://deploycenter.app/appcast.xml"
    strategy :sparkle, &:short_version
  end

  depends_on formula: "jq"
  depends_on macos: :sequoia

  # The app updates itself (Sparkle, signed appcast on deploycenter.app), so "brew upgrade"
  # leaves it alone unless --greedy is given; brew still sees the new version via livecheck.
  auto_updates true

  app "Deploy Center.app"

  # Every launchd job of the app and the script (guard, autofix, perf, mcp ...) would call a deleted program
  # otherwise, and one with KeepAlive would be started again and again. The wildcards cover new jobs too.
  uninstall launchctl: [
              "app.deploycenter.*",
              "com.deploycenter.*",
            ],
            quit:      "app.deploycenter.mac"

  # ~/.config/deploys stays: it holds which repo each disconnected Vercel project came from.
  zap trash: [
    "~/Library/Application Support/app.deploycenter.mac",
    "~/Library/Caches/app.deploycenter.mac",
    "~/Library/HTTPStorages/app.deploycenter.mac",
    "~/Library/Logs/DeployCenter.log",
    "~/Library/Preferences/app.deploycenter.mac.plist",
    "~/Library/WebKit/app.deploycenter.mac",
  ]

  caveats <<~EOS
    Homebrew 6 installs from this tap only after you trust it once:
      brew trust pschmetzer/tap
    Without admin rights, install into your own Applications folder:
      brew install --cask --appdir="$HOME/Applications" deploy-center
    The app does not put the deploys command into your Terminal on its own. For that, click
    Settings > Help > Install the deploys command, or:
      brew install pschmetzer/tap/deploys
  EOS
end
