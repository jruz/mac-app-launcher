set working-directory := '..'

test *ARGS:
    nu scripts/nushell-test.nu . {{ ARGS }}

check:
    fd \
        --hidden \
        --absolute-path \
        --extension nu \
        --exec nu --no-config-file \
        --commands 'if not (nu-check --debug "{}") { exit 1 }'
    nu-lint --config .tools/nu-lint.toml .

fix:
    nu-lint fix --config .tools/nu-lint.toml .
