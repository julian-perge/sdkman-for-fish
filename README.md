# SDKMAN! for fish

Use [SDKMAN!] in [fish]: the `sdk` command, the SDKs it installs, and tab completion.

[![Tests](https://github.com/julian-perge/sdkman-for-fish/actions/workflows/test.yml/badge.svg)](https://github.com/julian-perge/sdkman-for-fish/actions/workflows/test.yml)
[![License](https://img.shields.io/github/license/julian-perge/sdkman-for-fish.svg)](LICENSE)

```console
$ sdk use java 21.0.12-graal
Using java version 21.0.12-graal in this shell.

$ java -version 2>&1 | head -1
java version "21.0.12" 2026-07-21 LTS

$ sdk install java 25<Tab>
25.0.1.0-sem  25.0.2.0+10-open  25.0.2.r25-mandrel  25.0.4.1-mandrel  ...
```

## Install

You need fish 3.5 or newer, [fisher] 4 or newer, and bash 4 or newer.
macOS ships bash 3.2, so run `brew install bash` there first.
If `fisher list` shows another `sdkman-for-fish`, remove it with `fisher remove <owner>/sdkman-for-fish`.

```fish
fisher install julian-perge/sdkman-for-fish
```

Then run `sdk version`. If SDKMAN! is missing, the plugin offers to install it. After that installation, open a new shell.

## What you get

SDKMAN! installs and switches versions of Java, Gradle, Maven and other SDKs, but it only supports bash and zsh.
This plugin runs `sdk` in bash and copies the resulting `PATH`, `*_HOME` and `SDKMAN_*` variables into your fish session.

- **Versions on Tab.** `sdk install <candidate> <Tab>` lists the versions that SDKMAN! offers for your platform.
  `use`, `default`, `home` and `uninstall` list the versions that you have installed.
- **The right version per project.** With [one setting](#switch-versions-per-project), entering a directory applies its `.sdkmanrc`.
- **No clashes with your aliases.** It still works if you replaced `ls`, `cat` or `rm` with a function or an alias.
- **The right bash on macOS.** It finds bash 4 or newer, even if bash 3.2 comes first on the `PATH`.

## Switch versions per project

Set `sdkman_auto_env=true` in `~/.sdkman/etc/config`.
fish then applies the `.sdkmanrc` of a directory when you enter it, and restores your defaults when you leave:

```console
$ cat my-project/.sdkmanrc
ant=1.9.9

$ cd my-project
Using ant version 1.9.9 in this shell.

$ cd ..
Restored ant version to 1.10.1 (default)
```

This also works for the directory that a new shell starts in.
Run `sdk env init` to create a `.sdkmanrc`.

## Use a custom SDKMAN! location

The plugin looks for SDKMAN! in `~/.sdkman`. If yours is somewhere else, set `SDKMAN_DIR` once:

```fish
set -Ux SDKMAN_DIR /your/path/to/sdkman
```

To keep the path in a file instead, put this line in `~/.config/fish/conf.d/config_sdk.fish`:

```fish
set -g __sdkman_custom_dir /your/path/to/sdkman
```

The file name matters, because fish loads `conf.d` in alphabetical order and this file must run before `sdk.fish`.
If you set both variables, `__sdkman_custom_dir` wins.
If you set `SDKMAN_DIR` in `config.fish`, your SDKs are on the `PATH` only after the first `sdk` command.

## Tested versions

| System | fish | SDKMAN! | How |
|---|---|---|---|
| Ubuntu 26.04 LTS | 4.2 | 5.24.0 | full test suite |
| macOS 27 | 4.9 | 5.23.0 | by hand |

[CI](https://github.com/julian-perge/sdkman-for-fish/actions/workflows/test.yml) also runs the test suite on the current Ubuntu and macOS runners of GitHub.

## Contribute

Pull requests are welcome. Run the tests in a container, because they change the SDKMAN! and fish setup of the machine they run on:

```fish
git clone https://github.com/julian-perge/sdkman-for-fish.git
cd sdkman-for-fish
docker build -t sdkman-for-fish-tests -f test/Dockerfile .
docker run --rm -it sdkman-for-fish-tests
```

To run one feature, name its file:

```fish
docker run --rm sdkman-for-fish-tests features/completions.feature
```

In JetBrains IDEs, the included `Run Tests` configuration does the same.

## Acknowledgements

This is a fork of the plugin by Raphael Reitzig, with fixes for the open issues of the original.
The [changelog](CHANGELOG.md) lists them and credits the contributors.

- [Ted Wise](https://github.com/ctwise) wrote the original completions, see their [blog post from 2016](http://tedwise.com/2016/02/26/using-sdkman-with-the-fish-shell).
- [Koala Yeung](https://github.com/yookoala) wrote the original code that loads the binaries, see [their comment on sdkman/sdkman-cli#294](https://github.com/sdkman/sdkman-cli/issues/294#issuecomment-318252058).
- [codecentric](https://codecentric.de) gave Raphael Reitzig [20% time](https://en.wikipedia.org/wiki/20%25_Project) to move the tests to Cucumber.

[MIT licensed](LICENSE).

[SDKMAN!]: https://sdkman.io
[fish]: https://fishshell.com
[fisher]: https://github.com/jorgebucaran/fisher
