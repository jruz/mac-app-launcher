use std/assert

const SCRIPT = path self | path dirname | path join release.nu
const MOCK = path self | path dirname | path join release.mock.nu
const PROJECT = 'AppLauncher.xcodeproj/project.pbxproj'

def write-just-mock [bin: path]: nothing -> nothing {
    '#!/usr/bin/env nu
        def --wrapped main [...arguments: string] {
            let call = ($arguments | str join " ")
            $"($call)\n" | save --append $"($env.RELEASE_TEST_STATE).just"
            if $arguments.0 == "swift::archive" {
                mkdir ($arguments.1 | path dirname)
                cp --force AppLauncher.xcodeproj/project.pbxproj $arguments.1
            }
        }
    ' | save ($bin | path join just)
}

def write-mocks [root: path]: nothing -> nothing {
    let bin = ($root | path join bin)
    mkdir $bin
    cp $MOCK ($bin | path join gh)
    write-just-mock $bin
    ^chmod +x ($bin | path join gh) ($bin | path join just)
    '[]' | save ($root | path join releases.json)
}

def write-project [repo: path]: nothing -> nothing {
    mkdir ($repo | path join AppLauncher.xcodeproj)
    cd $repo
    "MARKETING_VERSION = 0.1.0;\nCURRENT_PROJECT_VERSION = 1;\nMARKETING_VERSION = 0.1.0;\n" | save $PROJECT
    '.build/' | save .gitignore
}

def commit-project [repo: path]: nothing -> nothing {
    cd $repo
    ^git init --quiet --initial-branch=main
    ^git config user.name Fixture
    ^git config user.email fixture@example.com
    ^git config commit.gpgsign false
    ^git config core.hooksPath /dev/null
    ^git add .
    ^git commit --quiet --message initial
}

def push-project [remote: path]: nothing -> nothing {
    ^git init --quiet --bare --initial-branch=main $remote
    ^git remote add origin $"file://($remote)"
    ^git push --quiet origin main
}

def write-tap [tap: path]: nothing -> nothing {
    let casks = ($tap | path join Casks)
    mkdir $casks
    "cask \"app-launcher\" do\n  version \"0.1.0\"\n  sha256 \"old\"\nend\n" | save ($casks | path join app-launcher.rb)
    commit-project $tap
    cd $tap
    ^git config receive.denyCurrentBranch ignore
}

def cask [f: record]: nothing -> list<string> {
    let content = (^git --git-dir $f.tap show main:Casks/app-launcher.rb)
    $content | lines | where $it =~ 'version|sha256' | str trim
}

def expected-cask [f: record]: nothing -> list<string> {
    let manifest = (^git --git-dir $f.remote show main:release.json | from json)
    let hash = ($manifest.digest | str replace 'sha256:' '')
    [$'version "($manifest.version)"' $'sha256 "($hash)"']
}

def fixture []: nothing -> record {
    let root = (mktemp --directory)
    let repo = ($root | path join project)
    let remote = ($root | path join remote.git)
    let tap = ($root | path join tap)
    write-tap $tap
    write-mocks $root
    write-project $repo
    commit-project $repo
    cd $repo
    push-project $remote
    {
        root: $root
        repo: $repo
        remote: $remote
        tap: ($tap | path join .git)
        state: ($root | path join releases.json)
        base: (remote-head $remote)
    }
}

def remote-head [remote: path]: nothing -> string {
    ^git --git-dir $remote rev-parse main | str trim
}

def commit-unpushed [repo: path]: nothing -> nothing {
    cd $repo
    ^git commit --quiet --allow-empty --message unpushed
}

def invoke [f: record, arguments: list<string>, --mode: string]: nothing -> record {
    cd $f.repo
    with-env {
        PATH: ($env.PATH | prepend ($f.root | path join bin))
        RELEASE_TEST_STATE: $f.state
        RELEASE_TEST_REMOTE: $f.remote
        RELEASE_TEST_TAP: $f.tap
        GIT_CONFIG_GLOBAL: /dev/null
        GIT_AUTHOR_NAME: Fixture
        GIT_AUTHOR_EMAIL: fixture@example.com
        GIT_COMMITTER_NAME: Fixture
        GIT_COMMITTER_EMAIL: fixture@example.com
        RELEASE_TEST_MODE: (if $mode == null { 'normal' } else { $mode })
    } {
        ^nu $SCRIPT ...$arguments | complete
    }
}

def archives [f: record]: nothing -> list<string> {
    open --raw $"($f.state).just" | lines | where $it starts-with 'swift::archive'
}

def clean [f: record]: nothing -> nothing {
    rm --permanent --recursive $f.root
}

def test-publish-releases-the-pushed-commit []: nothing -> nothing {
    let f = fixture
    let result = (invoke $f [publish 0.2.0])
    assert equal $result.exit_code 0 $result.stderr
    let head = (remote-head $f.remote)
    let tag = (^git --git-dir $f.remote rev-parse v0.2.0 | str trim)
    assert equal $tag $head
    let versions = (^git --git-dir $f.remote show $"main:($PROJECT)" | lines | where $it starts-with MARKETING)
    assert equal ($versions | uniq) ['MARKETING_VERSION = 0.2.0;']
    let manifest = (^git --git-dir $f.remote show main:release.json | from json)
    let release = (open $f.state | first)
    assert equal $release.draft false
    assert equal ($release.assets | first) {name: App-Launcher-0.2.0.zip, digest: $manifest.digest}
    assert equal (open --raw $"($f.state).just" | lines | first) 'check test'
    assert equal (cask $f) (expected-cask $f)
    clean $f
}

def test-bump-continues-from-the-project-version []: nothing -> nothing {
    let f = fixture
    for kind in [patch minor major] {
        let result = (invoke $f [bump $kind])
        assert equal $result.exit_code 0 $result.stderr
    }
    assert equal (open $f.state | get tag_name) [v0.1.1 v0.2.0 v1.0.0]
    clean $f
}

def test-bump-rejects-an-unknown-kind []: nothing -> nothing {
    let f = fixture
    let result = (invoke $f [bump typo])
    assert equal $result.exit_code 1
    assert str contains $result.stderr 'Expected patch, minor, or major'
    clean $f
}

def test-publish-rejects-unpushed-commits []: nothing -> nothing {
    let f = fixture
    commit-unpushed $f.repo
    let result = (invoke $f [publish 0.2.0])
    assert equal $result.exit_code 1
    assert str contains $result.stderr 'nothing to pull or push'
    assert equal (remote-head $f.remote) $f.base
    clean $f
}

def test-publish-rejects-uncommitted-changes []: nothing -> nothing {
    let f = fixture
    'changed' | save --append ($f.repo | path join .gitignore)
    let result = (invoke $f [publish 0.2.0])
    assert equal $result.exit_code 1
    assert str contains $result.stderr 'clean checkout'
    clean $f
}

def test-publish-waits-for-the-uploaded-zip []: nothing -> nothing {
    let f = fixture
    let result = (invoke $f [publish 0.2.0] --mode slow-listing)
    assert equal $result.exit_code 0 $result.stderr
    assert str contains $result.stderr 'Waiting for GitHub'
    assert equal (open $f.state | get tag_name) [v0.2.0]
    clean $f
}

def test-publish-resumes-a-failed-upload []: nothing -> nothing {
    let f = fixture
    let failed = (invoke $f [publish 0.2.0] --mode upload-fails)
    assert not equal $failed.exit_code 0
    assert equal (remote-head $f.remote) $f.base
    let resumed = (invoke $f [publish 0.2.0])
    assert equal $resumed.exit_code 0 $resumed.stderr
    assert equal (archives $f | length) 1
    assert equal (open $f.state | get tag_name) [v0.2.0]
    clean $f
}

def test-publish-retries-a-failed-cask-update []: nothing -> nothing {
    let f = fixture
    let failed = (invoke $f [publish 0.2.0] --mode tap-fails)
    assert not equal $failed.exit_code 0
    assert equal (cask $f) ['version "0.1.0"' 'sha256 "old"']
    let retried = (invoke $f [publish 0.2.0])
    assert equal $retried.exit_code 0 $retried.stderr
    assert equal (cask $f) (expected-cask $f)
    assert equal (archives $f | length) 1
    clean $f
}

def test-publish-resumes-after-the-push []: nothing -> nothing {
    let f = fixture
    let failed = (invoke $f [publish 0.2.0] --mode publish-fails)
    assert not equal $failed.exit_code 0
    let pushed = (remote-head $f.remote)
    assert not equal $pushed $f.base
    assert equal (open $f.state | first | get draft) true
    for attempt in 1..2 {
        let resumed = (invoke $f [publish 0.2.0])
        assert equal $resumed.exit_code 0 $"attempt ($attempt): ($resumed.stderr)"
    }
    assert equal (remote-head $f.remote) $pushed
    assert equal (archives $f | length) 1
    clean $f
}
