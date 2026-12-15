Feature: Corner Cases

    Background:
        Given candidate ant is installed at version 1.9.9
        And   candidate ant is installed at version 1.10.1

    Scenario: sdk not initialized in this shell
        Given environment variable SDKMAN_DIR is not set
        When  a new Fish shell is launched
        Then  environment variable SDKMAN_DIR has the original value

    Scenario: Custom installation path via env var
        Given SDKMAN! is installed at /tmp/sdkman
        And   environment variable SDKMAN_DIR is set to "/tmp/sdkman"
        When  we run "sdk version" in Fish
        Then  the exit code is 0
        And   the output contains "SDKMAN!"
        And   environment variable SDKMAN_DIR has value "/tmp/sdkman"
        And   environment variable ANT_HOME has value "/tmp/sdkman/candidates/ant/current"

    Scenario: Custom installation path via fish config
        Given SDKMAN! is installed at /tmp/sdkman
        And   environment variable SDKMAN_DIR is set to "/something/wicked"
        And   fish config file config_sdk.fish exists with content
            """
            set -g __sdkman_custom_dir /tmp/sdkman
            """
        When  we run "sdk version" in Fish
        Then  the exit code is 0
        And   the output contains "SDKMAN!"
        And   environment variable SDKMAN_DIR has value "/tmp/sdkman"
        And   environment variable ANT_HOME has value "/tmp/sdkman/candidates/ant/current"

    Scenario: Custom installation path set after the plugin is loaded
        Given SDKMAN! is installed at /tmp/sdkman
        And   fish config contains `set -gx SDKMAN_DIR /tmp/sdkman`
        When  we run "sdk version" in Fish
        Then  the exit code is 0
        And   the output contains "SDKMAN!"
        And   environment variable SDKMAN_DIR has value "/tmp/sdkman"
        And   environment variable ANT_HOME has value "/tmp/sdkman/candidates/ant/current"

    Scenario: Switching to another SDKMAN! installation
        When  we run fish script
            """
            cp -r ~/.sdkman /tmp/other-sdkman
            rm -r /tmp/other-sdkman/candidates/ant
            set -gx SDKMAN_DIR /tmp/other-sdkman
            sdk version
            rm -r /tmp/other-sdkman
            echo "ANT_HOME=$ANT_HOME"
            echo "ant entries on PATH: "(string match "*/candidates/ant/*" $PATH | count)
            echo "SDKMAN_CANDIDATES_DIR=$SDKMAN_CANDIDATES_DIR"
            """
        Then  the output contains "SDKMAN!"
        And   the output contains "ANT_HOME="
        And   the output contains "ant entries on PATH: 0"
        And   the output contains "SDKMAN_CANDIDATES_DIR=/tmp/other-sdkman/candidates"

    Scenario: Plugin manager loads the plugin from within a function
        When  we run fish script
            """
            fish --no-config -c '
                function install_plugin
                    source ~/.config/fish/conf.d/sdk.fish
                    source ~/.config/fish/functions/sdk.fish
                end
                install_plugin
                sdk version </dev/null
            '
            """
        Then  the output contains "SDKMAN!"

    Scenario Outline: Completions with custom installation path
        Given SDKMAN! is installed at /tmp/sdkman
        And   environment variable SDKMAN_DIR is set to "/tmp/sdkman"
        When the user enters "<cmd>" into the prompt
        Then completion should propose "<completions>"
        Examples:
            | cmd             | completions   |
            | install an      | ant           |
            | uninstall an    | ant           |
            | uninstall ant 1 | 1.10.1, 1.9.9 |
            | list an         | ant           |
            | use an          | ant           |
            | use ant 1       | 1.10.1, 1.9.9 |
            | default an      | ant           |
            | default ant 1   | 1.10.1, 1.9.9 |
            | home an         | ant           |
            | home ant 1      | 1.10.1, 1.9.9 |
            | current an      | ant           |
            | upgrade an      | ant           |

    Scenario: Functions that shadow common tools
        Given fish config file config_sdk.fish exists with content
            """
            for tool in awk basename bash cat curl dirname env find grep ls mkdir mktemp rm sed sort which whoami
                function $tool
                    echo garbage
                end
            end
            """
        When  we run "sdk use ant 1.9.9" in Fish
        Then  the exit code is 0
        And   the output contains "Using ant version 1.9.9 in this shell."
        And   the output does not contain "garbage"
        And   environment variable ANT_HOME ends with "/.sdkman/candidates/ant/1.9.9"
        When  the user enters "uninstall an" into the prompt
        Then  completion should propose "ant"
        And   completion should not propose garbage
        When  the user enters "uninstall ant 1" into the prompt
        Then  completion should propose "1.10.1, 1.9.9"
        And   completion should not propose garbage

    Scenario: The first bash on the PATH is too old for SDKMAN!
        Given file /tmp/old-bash/bash exists with content
            """
            #!/bin/sh
            echo "bad substitution" >&2
            exit 1
            """
        And   file /tmp/old-bash/bash is executable
        And   environment variable PATH is set to "/tmp/old-bash:$PATH"
        When  we run "sdk use ant 1.9.9" in Fish
        Then  the exit code is 0
        And   the output contains "Using ant version 1.9.9 in this shell."

    Scenario: Clearing the environment resets SDKMAN_ENV
        Given file /tmp/env-test/.sdkmanrc exists with content
            """
            ant=1.9.9
            """
        When  we run fish script
            """
            cd /tmp/env-test
            sdk env
            echo "SDKMAN_ENV=$SDKMAN_ENV"
            sdk env clear
            echo "SDKMAN_ENV=$SDKMAN_ENV"
            """
        Then  the output contains "SDKMAN_ENV=/tmp/env-test"
        And   the output contains "SDKMAN_ENV="

    Scenario: Install a candidate in a session initialized by an older SDKMAN! release
        Given environment variable SDKMAN_CANDIDATES_DIR is set to "$HOME/.sdkman/candidates"
        When  we run "sdk install kscript" in Fish
        Then  the exit code is 0
        And   the output contains "Done installing!"

    Scenario: PATH should contain only valid paths
        Given candidate kscript is installed
        When  candidate kscript is uninstalled
        Then  environment variable PATH cannot contain "sdkman/candidates/kscript/"

    Scenario: Uninstalled candidate disappears from the current session
        Given candidate kscript is installed at version 1.0.0
        When  we run "sdk uninstall --force kscript 1.0.0" in Fish
        Then  the exit code is 0
        And   environment variable PATH does not contain "sdkman/candidates/kscript/"
        And   environment variable PATH does contain "sdkman/candidates/ant/current/bin"
        And   environment variable KSCRIPT_HOME has no value

    # TODO: add test that fails if `test` in conf.d/sdk.fish:80 errors (cf issue #28 et al.)
