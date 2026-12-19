class AniCliMx < Formula
  desc "Spanish-first terminal client for anime, movies, series and doramas"
  homepage "https://github.com/Gildedboy/ani-cli-mx"
  url "https://github.com/Gildedboy/ani-cli-mx/archive/refs/tags/v3.0.14.tar.gz"
  sha256 "4fe4833c0d2a84ef4a87087aae58e526f417b1cd058e6d2e6c7397a4a6443060"
  license "GPL-3.0-or-later"
  head "https://github.com/Gildedboy/ani-cli-mx.git", branch: "main"

  depends_on "coreutils"
  depends_on "fzf"
  depends_on "gnu-sed"
  depends_on "grep"
  depends_on :macos
  depends_on "mpv"

  uses_from_macos "curl"
  uses_from_macos "python"

  def install
    libexec.install "ani-cli-mx-core"
    man1.install "ani-cli-mx.1"

    # ani-cli-mx-core relies on GNU sed/grep/timeout/mktemp behavior. Expose
    # only those tools: GNU tr mangles UTF-8 text such as "películas" on macOS.
    gnubin = libexec/"gnubin"
    gnubin.mkpath
    ln_sf formula_opt_bin("gnu-sed")/"gsed", gnubin/"sed"
    ln_sf formula_opt_bin("grep")/"ggrep", gnubin/"grep"
    ln_sf formula_opt_bin("coreutils")/"gtimeout", gnubin/"timeout"
    ln_sf formula_opt_bin("coreutils")/"gmktemp", gnubin/"mktemp"

    (bin/"ani-cli-mx").write <<~SH
      #!/bin/sh
      PATH="#{opt_libexec}/gnubin:$PATH"
      export PATH

      # Keep IINA when it is installed; otherwise use the mpv dependency.
      if [ -z "${ANI_CLI_PLAYER:-}" ] &&
          [ ! -x /Applications/IINA.app/Contents/MacOS/iina-cli ] &&
          ! command -v iina >/dev/null 2>&1; then
          ANI_CLI_PLAYER=mpv
          export ANI_CLI_PLAYER
      fi

      export ANI_CLI_NAME="ani-cli-mx"
      export ANI_CLI_LOG_TAG="ani-cli-mx"
      export ANI_CLI_STATE_NAME="ani-cli-mx"
      exec "#{opt_libexec}/ani-cli-mx-core" "$@"
    SH
  end

  def caveats
    <<~EOS
      ani-cli-mx uses mpv for playback unless IINA is installed.
      To force a player, set ANI_CLI_PLAYER, for example:
        export ANI_CLI_PLAYER=mpv

      Optional download tools:
        brew install aria2 ffmpeg yt-dlp

      Update with Homebrew instead of `ani-cli-mx -U`:
        brew upgrade ani-cli-mx
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ani-cli-mx -V")
    assert_equal "a+b", pipe_output("#{libexec}/gnubin/sed 's|[[:space:]]\\+|+|g'", "a  b").chomp
  end
end
