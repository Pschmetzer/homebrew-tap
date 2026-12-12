class Deploys < Formula
  desc "Turn off Git auto-deploy on Vercel, Render and more, then deploy by hand"
  homepage "https://deploycenter.app/"
  url "https://github.com/Pschmetzer/deploy-center/releases/download/v0.17.0/deploys-cli-0.17.0.tar.gz"
  sha256 "97d2fa6b574f17855f8b46d844d00b15b8d427e0025991a755785867ff789269"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "jq"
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
    (bin/"deploys").write_env_script libexec/"deploys", {}
    doc.install "README-CLI.md"
    man1.install "man/deploys.1" if File.exist?("man/deploys.1")
  end

  def caveats
    <<~EOS
      Homebrew 6 installs from this tap only after you trust it once:
        brew trust pschmetzer/tap
      For Vercel install the Vercel CLI (npm install -g vercel); for what is waiting
      to deploy, the GitHub CLI (brew install gh). Then run: deploys doctor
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
