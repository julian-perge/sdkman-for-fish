# SDKMAN! for fish

[![license](https://img.shields.io/github/license/julian-perge/sdkman-for-fish.svg)](https://github.com/julian-perge/sdkman-for-fish/blob/main/LICENSE)
[![release](https://img.shields.io/github/release/julian-perge/sdkman-for-fish.svg)](https://github.com/julian-perge/sdkman-for-fish/releases/latest)
[![GitHub release date](https://img.shields.io/github/release-date/julian-perge/sdkman-for-fish.svg)](https://github.com/julian-perge/sdkman-for-fish/releases)
[![Tests](https://github.com/julian-perge/sdkman-for-fish/actions/workflows/test.yml/badge.svg)](https://github.com/julian-perge/sdkman-for-fish/actions/workflows/test.yml)
[![CodeQL](https://github.com/julian-perge/sdkman-for-fish/actions/workflows/codeql.yml/badge.svg)](https://github.com/julian-perge/sdkman-for-fish/actions/workflows/codeql.yml)

Makes command `sdk` from [SDKMAN!] usable from [fish], including auto-completion.
Also adds binaries from installed SDKs to the PATH.

This is a fork of the plugin by Raphael Reitzig, with fixes for the open issues of the original.
See the [changelog](CHANGELOG.md).

It has been tested with

 - fish 4.2 and SDKMAN! 5.24.0 on Ubuntu 26.04 LTS (all scenarios), and
 - fish 4.9 and SDKMAN! 5.23.0 on macOS 27 (by hand).

## Install

With [fisher] (install separately):

```
fisher install julian-perge/sdkman-for-fish
```

If `fisher list` shows another `sdkman-for-fish`, remove that one first with `fisher remove`.

_Note:_ 

 - Only compatible with fisher v4 upwards; v3 is no longer supported.
 - You have to install [SDKMAN!] separately.
 - Needs fish 3.5 or newer.
 - SDKMAN! needs bash 4 or newer. macOS ships bash 3.2, so run `brew install bash` there.
 - If you have installed SDKMAN! at a custom location, you need to either
   - set environment variable `SDKMAN_DIR` to that path with `set -Ux`, or 
   - add
     ```fish
     set -g __sdkman_custom_dir /your/path/to/sdkman
     ```
     to a fish config file
       [run _before_](https://fishshell.com/docs/current/language.html#configuration-files)
     `.config/fish/conf.d/sdk.fish`;
     for example, you can use `.config/fish/conf.d/config_sdk.fish`.
   - If _both_ are set, `__sdkman_custom_dir` is used.

## Usage

It's all in the background; you should be able to run `sdk` and
binaries installed with `sdk` as you would expect.

## Contribute

When you propose changes, 
please run the tests at least on one platform before creating a pull request.

As the tests may mess up your machine
-- you have been warned! -- 
the recommended way is to run them in a Docker container:

```fish
docker build -t sdkman-for-fish-tests -f test/Dockerfile .
docker run --rm -it sdkman-for-fish-tests
```

A run configuration for Jetbrains IDEs is included.

It is a also possible to run individual features, for instance:

```fish
docker run --rm sdkman-for-fish-tests features/completions.feature
```

## Acknowledgements

 * Completion originally by [Ted Wise](https://github.com/ctwise); see his
     [blog post from 2016](http://tedwise.com/2016/02/26/using-sdkman-with-the-fish-shell).
 * Binary loading originally by [Koala Yeung](https://github.com/yookoala);
     see [his comment on sdkman/sdkman-cli#294](https://github.com/sdkman/sdkman-cli/issues/294#issuecomment-318252058).
 * While this is predominantly a personal project,
   the initial migration to Cucumber tests was done as spike on
     [20% time](https://en.wikipedia.org/wiki/20%25_Project) 
   graciously provided by 
     [codecentric](https://codecentric.de).
   Thank you!

[SDKMAN!]: https://github.com/sdkman/sdkman-cli
[fish]: https://fishshell.com/
[fisher]: https://github.com/jorgebucaran/fisher
