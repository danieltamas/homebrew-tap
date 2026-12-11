cask "rundev" do
  version "0.4.3"
  sha256 "7c38ad5a44e88f6e22bdbbc8a1ef9db9585144fe0439ece6dd083ed6083758b9"

  url "https://github.com/danieltamas/run.dev/releases/download/v#{version}/RunDev-#{version}.zip"
  name "Run.dev"
  desc "Local dev services, HTTPS .local domains and deploys from the menu bar"
  homepage "https://getrun.dev"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "RunDev.app"
  binary "#{appdir}/RunDev.app/Contents/Resources/rundev"
  binary "#{appdir}/RunDev.app/Contents/Resources/rundev", target: "run.dev"

  # The app is signed ad hoc, not notarized. The curl installer leaves no quarantine flag, so the
  # app opens at once; the cask matches it instead of sending the user to System Settings.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/RunDev.app"],
                          writable_paths: ["RunDev.app"], writable_base: :appdir
  end

  # The daemon keeps services running when the app quits; uninstall stops it and its login unit.
  uninstall launchctl: "dev.run.rundev",
            quit:      "ro.danieltamas.rundev"

  zap trash: [
    "~/Library/Application Support/rundev",
    "~/Library/LaunchAgents/dev.run.rundev.plist",
    "~/Library/Preferences/ro.danieltamas.rundev.plist",
  ]

  caveats <<~EOS
    Run `rundev setup` once for .local domains on ports 80 and 443 (asks for your password).
    Run.dev updates itself from Settings, About. After such an update, run
    brew upgrade --cask danieltamas/tap/rundev once so Homebrew's record matches.
  EOS
end
