class Ahfail < Formula
  desc "Plays 'ah ah ah, you didn't say the magic word' on failed screen lock attempts"
  homepage "https://asger.xn--weirse-fya.dk/en/projects/ahfail"
  url "https://gitea.weircon.dk/agw/gtk-ahfail/archive/v0.10.2.tar.gz"
  sha256 "12e0a50cbb9634f71b48346839ffdee2c1d9c32cf95adea970632d6824dbe3c8"
  license "AGPL-3.0-only"

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "rust" => :build
  depends_on "gtk+3"
  depends_on "gstreamer"
  depends_on "gst-plugins-base"
  depends_on "gst-plugins-good"
  depends_on :macos

  def install
    # Pass libdir so the PAM module has DEFAULT_PATH baked in correctly for
    # both Intel (/usr/local/lib) and Apple Silicon (/opt/homebrew/lib).
    system "meson", "setup", "builddir",
           "--buildtype=release",
           "-Dlibdir=#{lib}"
    system "meson", "compile", "-C", "builddir"
    (lib/"ahfail").install "builddir/libahfail_pam.so"
    (lib/"ahfail").install "builddir/ahfail-display"
  end

  def caveats
    <<~EOS
      ahfail does not work on macOS yet.

      The Mac lock screen checks the password in a process that runs as root,
      and ahfail never starts a graphical program from a root process. Nothing
      happens on a wrong password, so do not add ahfail to /etc/pam.d.
      A Mac version is being worked on:
        https://asger.xn--weirse-fya.dk/en/projects/ahfail
    EOS
  end

  test do
    assert_predicate lib/"ahfail/libahfail_pam.so", :exist?
    assert_predicate lib/"ahfail/ahfail-display", :exist?
  end
end
