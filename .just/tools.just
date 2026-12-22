set working-directory := '..'

check:
    nix develop "path:$PWD/.tools" --command check

test *ARGS:
    nix develop "path:$PWD/.tools" --command just \
        --justfile .tools/justfile test {{ ARGS }}

fix:
    nix develop "path:$PWD/.tools" --command fix

renovate-dry-run:
    nix develop "path:$PWD/.tools" --command \
        just --justfile .tools/justfile renovate::dry-run
