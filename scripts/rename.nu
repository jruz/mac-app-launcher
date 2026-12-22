use std/assert

def main []: nothing -> nothing {
    let name = $env.APP_NAME
    let bundle = $env.BUNDLE_ID
    assert ($name =~ '^[A-Z][a-zA-Z0-9]*$')
    assert ($bundle =~ '^[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$')

    let paths = [
        Starter.xcodeproj/xcshareddata/xcschemes/Starter.xcscheme
        StarterKit/Sources/StarterKit
        StarterKit/Tests/StarterKitTests
        Starter.xcodeproj
        StarterKit
        StarterUITests
        Starter
    ]
    let files = [
        Starter.xcodeproj/project.pbxproj
        Starter.xcodeproj/xcshareddata/xcschemes/Starter.xcscheme
        Starter/Application.swift
        StarterKit/Package.swift
        StarterKit/Sources/StarterKit/Greeting.swift
        StarterKit/Tests/StarterKitTests/GreetingTests.swift
        StarterUITests/LaunchTests.swift
        .swiftformat
        .swiftlint.yml
        .just/swift.just
    ]
    for file in $files {
        let renamed = (open --raw $file | str replace --all Starter $name)
        let updated = ($renamed | str replace --all $"com.example.($name)" $bundle)
        $updated | save --force $file
    }
    for path in $paths {
        let target = ($path | path basename | str replace Starter $name)
        mv $path ($path | path dirname | path join $target)
    }
}
