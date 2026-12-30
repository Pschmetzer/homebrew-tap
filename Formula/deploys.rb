class Deploys < Formula
  desc "Turn off Git auto-deploy on Vercel, Render and more, then deploy by hand"
  homepage "https://deploycenter.app/"
  url "https://github.com/Pschmetzer/deploy-center/releases/download/v0.19.0/deploys-cli-0.19.0.tar.gz"
  sha256 "90a3de3b42f410cecfe88003d7a3e4bd147f6f97924c1227a8a99095b8db52e6"
  license "MIT"

  disable! date: "2026-12-30", because: "the CLI is no longer publicly distributed; it ships with the Mac app (cask deploy-center)"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "jq"
  depends_on "gh" => :recommended
  uses_from_macos "bash"
  uses_from_macos "curl"

  def install
    libexec.install "deploys", "VERSION"
    libexec.install "providers" if File.directory?("providers")
    # lib/: team file, two-person rule, observers, GitLab, simulate and ledger. deploys reads
    # it next to itself (libexec), like providers/.
    libexec.install "lib" if File.directory?("lib")
    # The pre-push hook `deploys hooks install` copies into a repo: it looks for it next to deploys.
    (libexec/"integrations/hooks").install "integrations/hooks/pre-push" if File.exist?("integrations/hooks/pre-push")
    # The shared webhook code `deploys notify` sources from next to deploys.
    (libexec/"integrations/lib").install "integrations/lib/post.sh" if File.exist?("integrations/lib/post.sh")
    # `deploys whatsnew` and `deploys shortcuts` read these next to deploys, as in a clone.
    libexec.install "CHANGELOG.md" if File.exist?("CHANGELOG.md")
    (libexec/"app").install "app/ShortcutSheet.swift" if File.exist?("app/ShortcutSheet.swift")
    (bin/"deploys").write_env_script libexec/"deploys", {}
    doc.install "README-CLI.md"
    man1.install Dir["man/deploys*.1"]
  end

  def caveats
    <<~EOS
      Homebrew 6 installs from this tap only after you trust it once:
        brew trust pschmetzer/tap
      For Vercel install the Vercel CLI (npm install -g vercel); for what is waiting
      to deploy, the GitHub CLI (brew install gh). Then run: deploys setup
      Manual page: man deploys.
      Tab completion: eval "$(deploys completion zsh)" in ~/.zshrc (or bash in ~/.bashrc).
    EOS
  end

  test do
    ENV["DEPLOYS_CONFIG"] = (testpath/"config").to_s
    assert_equal version.to_s, shell_output("#{bin}/deploys --version").strip
    assert_match "deploys doctor", shell_output("#{bin}/deploys --help")
  end
end
