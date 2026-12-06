class Ahfail < Formula
  desc "Plays 'ah ah ah, you didn't say the magic word' on failed screen lock attempts"
  homepage "https://asger.xn--weirse-fya.dk/en/projects/ahfail"
  url "https://gitea.weircon.dk/agw/gtk-ahfail/archive/v0.11.0.tar.gz"
  sha256 "8281c2fce58ff064558622827c8c8aea3e95cdc57880fe8f8ee3f44f5ebb76ae"
  license "AGPL-3.0-only"

  depends_on :macos

  def install
    system "swiftc", "-O", "macos/ahfail-agent.swift", "-o", "ahfail-agent"
    libexec.install "ahfail-agent"
    (pkgshare/"sprites").install Dir["assets/frame__*.png"]
    (pkgshare/"audio").install "assets/magic-word.mp3"
  end

  service do
    run opt_libexec/"ahfail-agent"
    keep_alive true
    process_type :interactive
    log_path var/"log/ahfail.log"
    error_log_path var/"log/ahfail.log"
  end

  def caveats
    <<~EOS
      Start the agent, which runs in the background as you:
        brew services start ahfail

      It needs an administrator account (only administrators may read the
      system log). Touch ID failures don't count, only a wrong typed password.
      Drawing on top of the lock screen uses a private macOS interface, tested
      on macOS 26; if a later macOS blocks it, the sound still plays.

      Show the effect once without locking:
        #{opt_libexec}/ahfail-agent --test

      If you added an ahfail line to /etc/pam.d with version 0.10, remove it:
        sudo sed -i '' '/ahfail/d' /etc/pam.d/screensaver
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{libexec}/ahfail-agent --version")
    assert_predicate pkgshare/"audio/magic-word.mp3", :exist?
  end
end
