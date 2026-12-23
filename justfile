mod git '.just/git.just'
mod just '.just/just.just'
mod nushell '.just/nushell.just'
mod swift '.just/swift.just'
mod tools '.just/tools.just'

default:
    just --list

setup:
    direnv allow
    just git::hooks-setup

check:
    slop-detector
    just just::fmt-check
    just swift::check

fix:
    just just::fmt-fix
    just swift::fix

test:
    just swift::test
    just nushell::test

build:
    just swift::build

ui-test:
    just swift::ui-test

run:
    just swift::run

install:
    just swift::install

[positional-arguments]
release +ARGS:
    nu scripts/release.nu "$@"

rename $APP_NAME $BUNDLE_ID:
    nu scripts/rename.nu
