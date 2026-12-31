#!/usr/bin/env python3
"""Write sidef.rb, with pinned versions and checksums.

usage: python3 gen_sidef_formula.py 26.12 > Formula/sidef.rb
"""
import hashlib
import json
import sys
import urllib.request

# Build order matters: Math::MPC needs Math::MPFR at build time.
MODULES = [
    "Math::GMPz",
    "Math::GMPq",
    "Math::MPFR",
    "Math::MPC",
    "Math::Prime::Util::GMP",
    "Math::Prime::Util",
    "Algorithm::Combinatorics",
    "Algorithm::Loops",
    "Data::Dump",
    "Term::ReadLine::Gnu",
]

TEMPLATE = r'''class Sidef < Formula
  desc "High-level programming language with strong number-theory support"
  homepage "https://github.com/trizen/sidef"
  url "@URL@"
  sha256 "@SHA@"
  license "Artistic-2.0"
  head "https://github.com/trizen/sidef.git", branch: "master"

  depends_on "gmp"
  depends_on "libmpc"
  depends_on "mpfr"
  depends_on "perl"
  depends_on "readline"

@RESOURCES@
  def install
    perl = formula_opt_bin("perl")/"perl"
    ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"

    resources.each do |r|
      r.stage do
        args = ["INSTALL_BASE=#{libexec}"]
        args << "--prefix=#{formula_opt_prefix("readline")}" if r.name == "Term::ReadLine::Gnu"
        system perl, "Makefile.PL", *args
        system "make"
        system "make", "install"
      end
    end

    system perl, "Makefile.PL", "INSTALL_BASE=#{libexec}"
    system "make"
    system "make", "install"

    (bin/"sidef").write_env_script libexec/"bin/sidef", PERL5LIB: ENV["PERL5LIB"]
  end

  test do
    assert_equal "1267650600228229401496703205376",
                 shell_output("#{bin}/sidef -E 'say 2**100'").strip
    assert_equal "274177 67280421310721",
                 shell_output("#{bin}/sidef -E 'say factor(2**64 + 1).join(\" \")'").strip
  end
end
'''


def get(url):
    with urllib.request.urlopen(url, timeout=60) as response:
        return response.read()


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)

    url = f"https://github.com/trizen/sidef/archive/refs/tags/{sys.argv[1]}.tar.gz"
    sha = hashlib.sha256(get(url)).hexdigest()

    resources = ""
    for name in MODULES:
        info = json.loads(get(f"https://fastapi.metacpan.org/v1/download_url/{name}"))
        resources += (
            f'  resource "{name}" do\n'
            f'    url "{info["download_url"]}"\n'
            f'    sha256 "{info["checksum_sha256"]}"\n'
            f"  end\n\n"
        )

    text = TEMPLATE.replace("@URL@", url).replace("@SHA@", sha)
    print(text.replace("@RESOURCES@", resources.rstrip("\n") + "\n"), end="")


if __name__ == "__main__":
    main()

