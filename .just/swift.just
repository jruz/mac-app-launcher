set working-directory := '..'

scheme := "Launcher"
sources := scheme + " " + scheme + "Kit " + scheme + "UITests"

check:
    swiftformat {{ sources }} --lint
    swiftlint lint --strict

fix:
    swiftlint --fix
    swiftformat {{ sources }}

test:
    swift test --package-path {{ scheme }}Kit

_xcode CONFIGURATION ACTION:
    xcodebuild \
        -configuration {{ CONFIGURATION }} \
        -project {{ scheme }}.xcodeproj \
        -scheme {{ scheme }} \
        -destination 'platform=macOS' \
        -derivedDataPath .build \
        {{ ACTION }}

build:
    just swift::_xcode Debug build

ui-test:
    just swift::_xcode Debug test

run:
    just swift::build
    open .build/Build/Products/Debug/{{ scheme }}.app

install:
    #!/usr/bin/env nu
    ^just swift::_xcode Release build
    let app = "/Applications/{{ scheme }}.app"
    let product = ".build/Build/Products/Release/{{ scheme }}.app"
    ^codesign --verify --strict $product
    ^ditto $product $app
    ^codesign --verify --strict $app
