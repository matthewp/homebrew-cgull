# Homebrew formula for lendle, from the release archives. The release
# workflow fills this in (tools/pkg/formula.sh) and pushes it to the tap,
# github.com/matthewp/homebrew-cgull, as Formula/lendle.rb.
class Lendle < Formula
  desc "Borrow checker for C"
  homepage "https://lendle.cgull.org"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    on_arm do
      url "https://github.com/matthewp/lendle/releases/download/v0.2.1/lendle-macos-arm64.tar.gz"
      sha256 "bee18d3aa00d78f83238c11430083ae401f07163711a7ba0e5cb7522f64273e7"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/matthewp/lendle/releases/download/v0.2.1/lendle-linux-amd64.tar.gz"
      sha256 "fd75771641a42af49503de592458005548238de8d1376d2d7f9aa9836c716a6e"
    end
    on_arm do
      url "https://github.com/matthewp/lendle/releases/download/v0.2.1/lendle-linux-arm64.tar.gz"
      sha256 "e864bb73dabac833a54748499455169443f5a2e167feca705f9506a67caa9f32"
    end
  end

  def install
    # lendle finds Clang's headers next to its real path (bin/../lib/clang),
    # so bin/ and lib/ stay together and bin/lendle is a symlink.
    libexec.install "bin", "lib"
    bin.install_symlink libexec/"bin/lendle"
    include.install "include/lendle.h"
    man1.install "share/man/man1/lendle.1"
  end

  def caveats
    <<~EOS
      lendle.h is in #{HOMEBREW_PREFIX}/include. Copy it into your project,
      or pass -I#{HOMEBREW_PREFIX}/include after -- when you run lendle.
    EOS
  end

  test do
    (testpath/"ok.c").write <<~C
      #include <stddef.h>
      #include <stdlib.h>
      #include "lendle.h"

      void take(char *own p) { free(p); }

      int main(void) {
        char *p = malloc(4);
        take(p);
        return 0;
      }
    C
    (testpath/"twice.c").write <<~C
      #include <stdlib.h>

      int main(void) {
        char *p = malloc(4);
        free(p);
        free(p);
        return 0;
      }
    C
    assert_equal version.to_s, shell_output("#{bin}/lendle --version").chomp
    assert_match "lendle --help", shell_output("#{bin}/lendle --nope 2>&1", 2)
    system bin/"lendle", "ok.c", "--", "-I#{include}"
    assert_match "double free of 'p'", shell_output("#{bin}/lendle twice.c 2>&1", 1)
  end
end
