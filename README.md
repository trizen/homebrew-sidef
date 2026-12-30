# Homebrew tap for Sidef

Install [Sidef](https://github.com/trizen/sidef) with [Homebrew](https://brew.sh/).

Sidef is a high-level programming language inspired by Ruby and Raku, with arbitrary-precision arithmetic and a large collection of number-theory functions built in.

## Install

```sh
brew install trizen/sidef/sidef
```

This also installs the libraries Sidef needs (GMP, MPFR, MPC, Readline and Perl), plus its Perl modules. The modules are kept in Sidef's own directory, so your other Perl installations are not touched.

There are no prebuilt bottles yet, so Homebrew compiles the modules on your machine.

## Quick start

Start the interactive shell:

```sh
sidef
```

Run a one-liner:

```console
$ sidef -E 'say factor(2**128 + 1)'
[59649589127497217, 5704689200685129054721]

$ sidef -E 'say 100.primes.sum'
1060
```

Run a program. Save this as `fib.sf`:

```ruby
func fib(n) is cached {
    n < 2 ? n : (fib(n-1) + fib(n-2))
}

say fib(100)    #=> 354224848179261915075
```

```sh
sidef fib.sf
```

To run it directly, add `#!/usr/bin/env sidef` as the first line and make the file executable with `chmod +x fib.sf`.

`sidef -h` lists all options, and `sidef -H` opens the interactive help for exploring the documentation.

## Optional: PARI/GP and FactorDB

Sidef can use [PARI/GP](https://pari.math.u-bordeaux.fr/) in several methods where it excels:

```sh
brew install pari
sidef -N 'USE_PARI_GP=1' script.sf
```

It can also query [factordb.com](https://factordb.com/) when factoring large integers. This needs network access and sends the numbers to that site:

```sh
sidef -N 'USE_FACTORDB=1' script.sf
```

## Upgrade

```sh
brew update
brew upgrade sidef
```

To build the latest development version from the `master` branch instead:

```sh
brew uninstall sidef    # only if already installed
brew install --HEAD trizen/sidef/sidef
```

## Uninstall

```sh
brew uninstall sidef
brew untap trizen/sidef
```

Your REPL history and cache remain in `~/.sidef/`; delete that directory if you no longer want them.

## Brewfile

```ruby
brew "trizen/sidef/sidef", trusted: true
```

## Troubleshooting

**Homebrew refuses to load the formula from an untrusted tap.** Homebrew requires third-party formulae to be trusted. Install with the full name shown above, or run:

```sh
brew trust --formula trizen/sidef/sidef
```

**Sidef stops working after a Perl upgrade.** The compiled modules must be rebuilt for the new Perl:

```sh
brew reinstall sidef
```

**The installation fails.** Run `brew update`, then try again with `brew install --verbose trizen/sidef/sidef`. If it still fails, [open an issue](https://github.com/trizen/homebrew-sidef/issues) with that output and the output of `brew config`.

For bugs in the language itself, use the [Sidef issue tracker](https://github.com/trizen/sidef/issues).

## Learn more

- [Beginner's guide](https://github.com/trizen/sidef/blob/master/SIDEF_BEGINNER_GUIDE.md)
- [Advanced guide](https://github.com/trizen/sidef/blob/master/SIDEF_ADVANCED_GUIDE.md)
- [Number theory guide](https://github.com/trizen/sidef/blob/master/NUMBER_THEORY_GUIDE.md)
- [Try Sidef online](https://tio.run/#sidef)

## For maintainers

Test changes to the formula with:

```sh
brew style trizen/sidef
brew audit --strict --online trizen/sidef/sidef
brew install --build-from-source trizen/sidef/sidef
brew test trizen/sidef/sidef
```

A scheduled workflow checks daily for new Sidef releases and opens a pull request. When its tests pass, publish it from **Actions → brew pr-pull → Run workflow**, entering the pull request number. This uploads the bottles and merges the change. Check the pinned CPAN `resource` blocks too when Sidef's dependencies change.

Homebrew documentation: [Formula Cookbook](https://docs.brew.sh/Formula-Cookbook) and [Taps](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap).

