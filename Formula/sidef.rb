class Sidef < Formula
  desc "High-level programming language with strong number-theory support"
  homepage "https://github.com/trizen/sidef"
  url "https://github.com/trizen/sidef/archive/refs/tags/26.12.tar.gz"
  sha256 "de87efeb014bfe9f82fce3917b520de152c3f185a09ca2b9e970e9cb315077f3"
  license "Artistic-2.0"
  head "https://github.com/trizen/sidef.git", branch: "master"

  depends_on "gmp"
  depends_on "libmpc"
  depends_on "mpfr"
  depends_on "perl"
  depends_on "readline"

  resource "Math::GMPz" do
    url "https://cpan.metacpan.org/authors/id/S/SI/SISYPHUS/Math-GMPz-0.69.tar.gz"
    sha256 "12a42f5e102fc6af208f7e6d7c28c5214ff6a1656b4b3c4488104017b2c4803c"
  end

  resource "Math::GMPq" do
    url "https://cpan.metacpan.org/authors/id/S/SI/SISYPHUS/Math-GMPq-0.70.tar.gz"
    sha256 "a66a263e17052b71457344fd610506fc1332af4c305e7873c08f419961384192"
  end

  resource "Math::MPFR" do
    url "https://cpan.metacpan.org/authors/id/S/SI/SISYPHUS/Math-MPFR-4.47.tar.gz"
    sha256 "9dd0caa8eca8c01412d1bcb049cf9051965ea140b6df49e87fc0669397095b90"
  end

  resource "Math::MPC" do
    url "https://cpan.metacpan.org/authors/id/S/SI/SISYPHUS/Math-MPC-1.43.tar.gz"
    sha256 "1cbda3ff1edcb61b4849b11cd2a86e9b5d2d650bd23e6be34c690b3ec2ecf31c"
  end

  resource "Math::Prime::Util::GMP" do
    url "https://cpan.metacpan.org/authors/id/D/DA/DANAJ/Math-Prime-Util-GMP-0.54.tar.gz"
    sha256 "5ad4be0f8d349432fbe10df67bc3a82b4bc4b0bade2a13e2c8a35b7fb9ddfd1f"
  end

  resource "Math::Prime::Util" do
    url "https://cpan.metacpan.org/authors/id/D/DA/DANAJ/Math-Prime-Util-0.75.tar.gz"
    sha256 "85c17cbeb5927d71f024a2e1f197bff61e1ca6da249053e1683b62c894bb8881"
  end

  resource "Algorithm::Combinatorics" do
    url "https://cpan.metacpan.org/authors/id/F/FX/FXN/Algorithm-Combinatorics-0.27.tar.gz"
    sha256 "8378da39ecdb37d5cc89cc130a3b1353fd75d56c7690905673473fe4c25cd132"
  end

  resource "Algorithm::Loops" do
    url "https://cpan.metacpan.org/authors/id/T/TY/TYEMQ/Algorithm-Loops-1.032.tar.gz"
    sha256 "437eebed042093b365c1a90c65e53bf9ca2859dd889a0ae845fe9f9da3c6c006"
  end

  resource "Data::Dump" do
    url "https://cpan.metacpan.org/authors/id/G/GA/GARU/Data-Dump-1.28.tar.gz"
    sha256 "2ce73373892b9b70170678530dac192ec3dfe9148bb06fec7becba536fc040df"
  end

  resource "Term::ReadLine::Gnu" do
    url "https://cpan.metacpan.org/authors/id/H/HA/HAYASHI/Term-ReadLine-Gnu-1.47.tar.gz"
    sha256 "3b07ac8a9b494c50aa87a40dccab3f879b92eb9527ac0f2ded5d4743d166b649"
  end


  def install
    perl = Formula["perl"].opt_bin/"perl"
    ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"

    resources.each do |r|
      r.stage do
        args = ["INSTALL_BASE=#{libexec}"]
        args << "--prefix=#{Formula["readline"].opt_prefix}" if r.name == "Term::ReadLine::Gnu"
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
