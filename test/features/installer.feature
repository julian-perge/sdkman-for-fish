Feature: Install SDKMAN! if necessary

    Scenario: Show where SDKMAN! was expected
        Given fish config contains `set -gx SDKMAN_DIR /tmp/nowhere`
        When  sdk is called in a terminal and user answers "n"
        Then  the terminal shows "installed in /tmp/nowhere. Install now?"

    Scenario:
        Given SDKMAN! is not installed
        When  sdk is called and user answers "n"
        Then  SDKMAN! is absent

    Scenario:
        Given SDKMAN! is not installed
        When  sdk is called and user answers "y"
        Then  SDKMAN! is present
