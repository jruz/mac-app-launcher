#!/usr/bin/env nu

use std/assert

def save-releases []: list<any> -> nothing {
    to json | save --force $env.RELEASE_TEST_STATE
}

def upload [draft: string, file: path]: list<any> -> nothing {
    let releases = $in
    let digest = (open --raw $file | hash sha256)
    let asset = {name: ($file | path basename), digest: $"sha256:($digest)"}
    ($releases
        | each {|release|
            if $release.tag_name == $draft { $release | update assets [$asset] } else { $release }
        }
        | save-releases)
}

def publish [request: record]: list<any> -> nothing {
    let releases = $in
    let remote = $env.RELEASE_TEST_REMOTE
    ^git --git-dir $remote merge-base --is-ancestor $request.commit main
    ^git --git-dir $remote tag $request.tag $request.commit
    assert ($releases | any {|release| $release.tag_name == $request.draft and $release.draft })
    ($releases
        | each {|release|
            if $release.tag_name == $request.draft { $release | merge {tag_name: $request.tag, draft: false} } else { $release }
        }
        | save-releases)
}

def --wrapped main [
    ...arguments: string # GitHub CLI arguments
]: nothing -> nothing {
    let releases = (open $env.RELEASE_TEST_STATE)
    let mode = $env.RELEASE_TEST_MODE
    match $arguments {
        [api --paginate --slurp 'repos/{owner}/{repo}/releases'] => {
            let pending = $"($env.RELEASE_TEST_STATE).pending"
            let listed = if ($pending | path exists) { $releases | update assets [] } else { $releases }
            rm --force $pending
            [$listed] | to json | print --no-newline
        }
        [repo clone 'jruz/homebrew-tap' $path] => {
            if $mode == 'tap-fails' { exit 19 }
            ^git clone --quiet $"file://($env.RELEASE_TEST_TAP)" $path
        }
        [release create $draft --draft --title $tag --notes ''] => {
            $releases | append {tag_name: $draft, draft: true, assets: []} | save-releases
        }
        [release upload $draft $file --clobber] => {
            if $mode == 'upload-fails' { exit 17 }
            $releases | upload $draft $file
            if $mode == 'slow-listing' { touch $"($env.RELEASE_TEST_STATE).pending" }
        }
        [release edit $draft --tag $tag --draft=false --target $commit] => {
            if $mode == 'publish-fails' { exit 18 }
            $releases | publish {draft: $draft, tag: $tag, commit: $commit}
        }
        _ => { exit 99 }
    }
}
