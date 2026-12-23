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
      url "https://github.com/matthewp/lendle/releases/download/v0.1.4/lendle-macos-arm64.tar.gz"
      sha256 "ec9800d991e90c59e02c6842cccafd34ca3883ea6070c3206d7a98c08bc9ada1"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/matthewp/lendle/releases/download/v0.1.4/lendle-linux-amd64.tar.gz"
      sha256 "53c7543a9549db6faedce32819df7f748ddf18b97981405984f0c7eeb1eec3ba"
    end
    on_arm do
      url "https://github.com/matthewp/lendle/releases/download/v0.1.4/lendle-linux-arm64.tar.gz"
      sha256 "588170202c17275e262c0a459fbd7db26574b5bee03468dfb450341763c13f82"
    end
  end

  def install
    # lendle finds Clang's headers next to its real path (bin/../lib/clang),
    # so bin/ and lib/ stay together and bin/lendle is a symlink.
    libexec.install "bin", "lib"
    bin.install_symlink libexec/"bin/lendle"
    include.install "include/lendle.h"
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
    assert_match "lendle #{version} ", shell_output("#{bin}/lendle --version")
    system bin/"lendle", "ok.c", "--", "-I#{include}"
    assert_match "double free of 'p'", shell_output("#{bin}/lendle twice.c 2>&1", 1)
  end
end
