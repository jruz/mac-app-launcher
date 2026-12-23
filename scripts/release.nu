use lib/log.nu

const PROJECT = 'AppLauncher.xcodeproj/project.pbxproj'
const MANIFEST = 'release.json'
const TAP = 'jruz/homebrew-tap'
const CASK = 'Casks/app-launcher.rb'

def valid-version [version: string]: nothing -> bool {
    $version =~ '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
}

def version-parts []: string -> list<int> {
    split row '.' | each {|part| $part | into int }
}

def bumped-version [version: string, kind: string]: nothing -> string {
    let parts = ($version | version-parts)
    match $kind {
        major => $"($parts.0 + 1).0.0"
        minor => $"($parts.0).($parts.1 + 1).0"
        patch => $"($parts.0).($parts.1).($parts.2 + 1)"
    }
}

def is-older [version: string, current: string]: nothing -> bool {
    let differences = ($version
        | version-parts
        | zip ($current | version-parts)
        | each {|pair| $pair.0 - $pair.1 }
        | where $it != 0)
    ($differences | is-not-empty) and ($differences | first) < 0
}

def project-version []: nothing -> string {
    (open --raw $PROJECT
        | parse --regex 'MARKETING_VERSION = (?<version>[^;]+);'
        | first
        | get version)
}

def set-project-version [version: string]: nothing -> nothing {
    let updated = (open --raw $PROJECT
        | str replace --all --regex 'MARKETING_VERSION = [^;]+;' $"MARKETING_VERSION = ($version);")
    $updated | save --force $PROJECT
}

def head-commit []: nothing -> string {
    ^git rev-parse HEAD | str trim
}

def manifest-commit []: nothing -> string {
    ^git log --max-count=1 --format=%H HEAD -- $MANIFEST | str trim
}

def is-pushed [commit: string]: nothing -> bool {
    (^git merge-base --is-ancestor $commit FETCH_HEAD | complete | get exit_code) == 0
}

def is-main-current []: nothing -> bool {
    let branch = (^git branch --show-current | str trim)
    let remote = (^git rev-parse FETCH_HEAD | str trim)
    $branch == 'main' and (head-commit) == $remote
}

def is-manifest-current [version: string]: nothing -> bool {
    ($MANIFEST | path exists) and (open $MANIFEST | get version) == $version
}

def artifact-path [version: string]: nothing -> path {
    $".build/dist/App-Launcher-($version).zip"
}

def write-manifest [version: string]: nothing -> nothing {
    let artifact = (artifact-path $version)
    let digest = (open --raw $artifact | hash sha256)
    let manifest = {
        version: $version
        asset: ($artifact | path basename)
        digest: $"sha256:($digest)"
    }
    let content = ($manifest | to json --indent 2)
    $"($content)\n" | save --force $MANIFEST
}

def commit-release [version: string]: nothing -> nothing {
    ^git add -- $PROJECT $MANIFEST
    ^git commit --only --message $"[tool] Release: ($version)" -- $PROJECT $MANIFEST
}

def build-release [version: string]: nothing -> nothing {
    ^just check test
    set-project-version $version
    ^just swift::archive (artifact-path $version)
    write-manifest $version
    commit-release $version
}

def find-release [tag: string]: nothing -> list<record> {
    let response = (^gh api --paginate --slurp 'repos/{owner}/{repo}/releases')
    $response | from json | flatten | where tag_name == $tag
}

def is-tag-available [release: record]: nothing -> bool {
    let tag_ref = $"refs/tags/($release.tag)"
    let refs = (^git ls-remote origin $tag_ref | lines)
    ($refs | is-empty) or ($refs | first | split row (char tab) | first) == $release.commit
}

def is-draft-complete [release: record]: nothing -> bool {
    let assets = (find-release $release.draft | get assets | flatten)
    $assets | any {|asset| $asset.name == $release.asset and $asset.digest == $release.digest }
}

def upload-draft [release: record]: nothing -> nothing {
    if (find-release $release.draft | is-empty) {
        ^gh release create $release.draft --draft --title $release.tag --notes ''
    }
    ^gh release upload $release.draft (artifact-path $release.version) --clobber
}

def is-draft-listed [release: record]: nothing -> bool {
    for attempt in 1..10 {
        if (is-draft-complete $release) {
            return true
        }
        log info $"Waiting for GitHub to list the uploaded zip \(($attempt)/10\)"
        sleep 2sec
    }
    false
}

def publish-release [release: record]: nothing -> nothing {
    if not (is-pushed $release.commit) {
        ^git push origin $"($release.commit):refs/heads/main"
    }
    ^gh release edit $release.draft --tag $release.tag --draft=false --target $release.commit
    log ok $"Published ($release.tag) at ($release.commit)"
}

def write-cask [tap: path]: nothing -> nothing {
    let manifest = (open $MANIFEST)
    let cask = ($tap | path join $CASK)
    let hash = ($manifest.digest | str replace 'sha256:' '')
    let current = 'version "[^"]+"\n  sha256 "[^"]+"'
    let latest = $"version \"($manifest.version)\"\n  sha256 \"($hash)\""
    let updated = (open --raw $cask | str replace --regex $current $latest)
    $updated | save --force $cask
}

def commit-cask [tap: path]: nothing -> nothing {
    let version = (open $MANIFEST | get version)
    cd $tap
    if (^git status --porcelain | is-not-empty) {
        ^git commit --all --message $"[deps] App Launcher: Update to ($version)"
    }
}

# Point the Homebrew cask at the version in release.json
def "main cask" []: nothing -> nothing {
    let tap = (mktemp --directory)
    ^gh repo clone $TAP $tap
    write-cask $tap
    commit-cask $tap
    ^git --git-dir ($tap | path join .git) push origin HEAD
    rm --permanent --recursive $tap
    log ok 'The Homebrew cask points to the latest release'
}

# Build and publish a version from main, or resume an interrupted release
def "main publish" [
    version: string # Version in 0.0.0 format
]: nothing -> nothing {
    if not (valid-version $version) {
        log error $"Invalid version ($version); expected 0.0.0"
        exit 1
    }
    if (^git status --porcelain --untracked-files=no | is-not-empty) {
        log error 'Release requires a clean checkout'
        exit 1
    }
    let tag = $"v($version)"
    if (find-release $tag | is-not-empty) {
        log info $"($tag) is already published"
        main cask
        return
    }
    ^git fetch --no-tags origin main
    if not (is-manifest-current $version) {
        if not (is-main-current) {
            log error 'Release from main with nothing to pull or push. Resume an interrupted release with: just release publish <version>'
            exit 1
        }
        if (is-older $version (project-version)) {
            log error $"($version) is older than (project-version) on main"
            exit 1
        }
        build-release $version
    }
    let commit = (manifest-commit)
    let release = (open $MANIFEST | merge {tag: $tag, commit: $commit, draft: $"($tag)-draft-($commit)"})
    if not (is-tag-available $release) {
        log error $"Tag ($tag) already points to a different commit"
        exit 1
    }
    if not (is-draft-complete $release) {
        upload-draft $release
    }
    if not (is-draft-listed $release) {
        log error $"Draft ($release.draft) does not match ($MANIFEST); cannot publish"
        exit 1
    }
    publish-release $release
    main cask
}

# Bump the project version and publish it
def "main bump" [
    kind: string # SemVer bump: patch, minor, or major
]: nothing -> nothing {
    if $kind not-in [patch minor major] {
        log error 'Expected patch, minor, or major'
        exit 1
    }
    main publish (bumped-version (project-version) $kind)
}

# Delete a GitHub release and its tag
def "main delete" [
    tag: string # Release tag such as v0.1.0
]: nothing -> nothing {
    ^gh release delete $tag --cleanup-tag --yes
}

# Build, publish, and manage app releases
def main []: nothing -> string {
    help main
}
