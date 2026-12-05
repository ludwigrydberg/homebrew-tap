class GitCarve < Formula
  desc "Turn messy Git changes into clean, reviewable patch series"
  homepage "https://github.com/ludwigrydberg/git-carve"
  url "https://github.com/ludwigrydberg/git-carve/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "b1a0657f2e9fe9cf04da064f914cf457b3707cce7ddbb17ac5559ea5c929a18b"
  license "MIT"
  head "https://github.com/ludwigrydberg/git-carve.git", branch: "master"

  depends_on "pkgconf" => :build
  depends_on "ncurses"

  def install
    # DATADIR is where git carve install-vim links to: opt stays the same
    # over upgrades, so brew upgrade updates the plugin too
    system "make", "install", "install-serve", "install-share",
           "PREFIX=#{prefix}", "SHAREDIR=#{pkgshare}",
           "DATADIR=#{opt_pkgshare}"
  end

  def caveats
    <<~EOS
      The Vim plugin (Vim 9) is in #{opt_pkgshare}/vim. To use it:
        git carve install-vim
      or with a plugin manager, the plugin in vim/ of the repository
      (it finds git-carve-serve in PATH).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/git-carve --version")
    # the server ends at the end of its input
    pipe_output(bin/"git-carve-serve", "", 0)
    # the link goes to the plugin through opt, as built in
    system bin/"git-carve", "install-vim", testpath/"pack/carve"
    assert_path_exists testpath/"pack/carve/plugin/carve.vim"
  end
end
