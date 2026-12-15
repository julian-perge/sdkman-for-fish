#!/usr/bin/fish

# Makes command and binaries from SDKMAN! available in fish.
# Delegates to bash for the `sdk` command.

# Copyright (c) 2018-2023 Raphael Reitzig
# MIT License (MIT)
# https://github.com/julian-perge/sdkman-for-fish

function __fish_sdkman_find_bash
    set -q __fish_sdkman_bash; and return

    for candidate in (command -s -a bash) /opt/homebrew/bin/bash /usr/local/bin/bash /home/linuxbrew/.linuxbrew/bin/bash
        if test -x $candidate; and $candidate -c '((BASH_VERSINFO[0] >= 4))' &>/dev/null
            set -g __fish_sdkman_bash $candidate
            return
        end
    end

    set -g __fish_sdkman_bash bash
    echo "WARNING: SDKMAN! needs bash 4 or newer, but none was found. On macOS, run 'brew install bash'." >&2
end

function __fish_sdkman_forget_candidates --argument-names keep
    set -l dirs
    for dir in $PATH
        if not string match -q -- "$SDKMAN_CANDIDATES_DIR/*" "$dir"; or test "$keep" = existing -a -d "$dir"
            set -a dirs "$dir"
        end
    end
    set -gx PATH $dirs

    for home in (set -gxn | string match '*_HOME')
        if string match -q -- "$SDKMAN_CANDIDATES_DIR/*" "$$home"; and not test "$keep" = existing -a -d "$$home"
            set -eg $home
        end
    end
end

# Runs the given command in bash, capturing some side effects
# and repeating them on the current fish shell.
# Returns the same status code as the given command.
function __fish_sdkman_run_in_bash
    # We need to leave stdin and stdout of sdk free for user interaction.
    # So, pipe relevant environment variables (which might have changed)
    # through a file.
    # But since now getting the exit code of sdk itself is a hassle,
    # pipe it as well.
    #
    # TODO: Can somebody get this to work without the overhead of a file?
    __fish_sdkman_find_bash
    set pipe (command mktemp)
    command $__fish_sdkman_bash -c "$argv[1];
             echo -e \"\$?\" > $pipe;
             env | grep -e '^SDKMAN_\|^PATH' >> $pipe;
             env | grep -i -E \"^(`echo \${SDKMAN_CANDIDATES_CSV} | sed 's/,/|/g'`)_HOME\" >> $pipe;
             echo \"SDKMAN_OFFLINE_MODE=\${SDKMAN_OFFLINE_MODE}\" >> $pipe;
             echo \"SDKMAN_ENV=\${SDKMAN_ENV}\" >> $pipe" # it's not an environment variable!
    set bashDump (command cat $pipe)
    command rm -f $pipe

    set sdkStatus $bashDump[1]
    set bashEnv $bashDump[2..-1]

    # If SDKMAN! succeeded, copy relevant environment variables
    # to the current shell (they might have changed)
    if [ $sdkStatus = 0 ]
        for line in $bashEnv
            set parts (string split "=" $line)
            set var $parts[1]
            set value (string join "=" $parts[2..-1])

            switch "$var"
            case "PATH"
                # Special treatment: need fish list instead
                # of colon-separated list.
                set value (string split : "$value")
            end

            set -gx $var $value
            # Note: This makes SDKMAN_{OFFLINE_MODE,ENV} environment variables.
            #       That gives it the behaviour we _want_!
        end

        __fish_sdkman_forget_candidates existing
    end

    return $sdkStatus
end

function __fish_sdkman_full_init
    if test -n "$SDKMAN_CANDIDATES_DIR"; and test "$SDKMAN_CANDIDATES_DIR" != "$SDKMAN_DIR/candidates"
        __fish_sdkman_forget_candidates
    end

    set -gx SDKMAN_DIR "$SDKMAN_DIR"
    __fish_sdkman_run_in_bash 'source "$SDKMAN_DIR/bin/sdkman-init.sh"'
end

function __fish_sdkman_run_with_sdk
    if test "$SDKMAN_CANDIDATES_DIR" != "$SDKMAN_DIR/candidates"
        __fish_sdkman_full_init
    end

    __fish_sdkman_run_in_bash 'eval "$(sed -E "s/^([[:space:]]*).*(__sdkman_export_candidate_home|to_path|export PATH).*/\1:/" "$SDKMAN_DIR/bin/sdkman-init.sh")" && '"$argv"
end

# Set up auto_env
function __fish_sdkman_autoenv --on-variable PWD
    if test -f "$SDKMAN_DIR/etc/config"; and string match -qr "^sdkman_auto_env=true" <"$SDKMAN_DIR/etc/config"
        # Run the (modified) init script, which performs the checks and calls for us!
        __fish_sdkman_run_with_sdk :
    end
end

# Account for custom install locations
if set -q __sdkman_custom_dir
    set -gx SDKMAN_DIR "$__sdkman_custom_dir"
end
if test -n "$SDKMAN_CANDIDATES_DIR"
    and string match -q -- '*/.sdkman' "$SDKMAN_DIR"
    and test "$SDKMAN_DIR" != "$HOME/.sdkman"
    and not test -O "$SDKMAN_DIR"
    and test -f "$HOME/.sdkman/bin/sdkman-init.sh"
    and not set -q __sdkman_custom_dir
    and not set -qU SDKMAN_DIR
    __fish_sdkman_forget_candidates
    set -eg (set -gxn | string match 'SDKMAN_*')
end
# Guard: SDKMAN! needs to be installed
if set -q SDKMAN_DIR; and not test -f "$SDKMAN_DIR/bin/sdkman-init.sh"
    echo "WARNING: SDKMAN! installation path set to $SDKMAN_DIR, but no installation found there"
    exit 0
end

# Unless overridden, use the default location:
if not set -q SDKMAN_DIR
    set -gx SDKMAN_DIR "$HOME/.sdkman"
end

# Guard: SDKMAN! needs to be installed
if not test -f "$SDKMAN_DIR/bin/sdkman-init.sh"
    exit 0
end

# If this is a subshell of a(n initialized) fish owned by the same user,
# no initialization necessary.
# Otherwise:
if test "$SDKMAN_CANDIDATES_DIR" != "$SDKMAN_DIR/candidates"; or not test -O "$SDKMAN_CANDIDATES_DIR"
    __fish_sdkman_full_init
else
    __fish_sdkman_autoenv
end
