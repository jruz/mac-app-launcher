# App Launcher

Open any app on your Mac with Command-Space and a few letters.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/dark.png">
  <img src="screenshots/light.png" alt="App Launcher showing Calculator, Calendar, Image Capture and Podcasts for the search ca">
</picture>

## Features

- Searches apps and nothing else.
- Matches the start of a name, any word in it or its initials.
- Opens over full-screen apps on the screen you are using.
- Finds new apps as you install them.
- Starts when you log in.
- Follows light and dark mode.

## Install

App Launcher needs macOS 26 or later.

```sh
brew tap jruz/tap
brew trust --cask jruz/tap/app-launcher
brew install --cask jruz/tap/app-launcher
```

You can also download the zip from the [latest release](https://github.com/jruz/mac-app-launcher/releases/latest).

## First launch

1. Open App Launcher from `/Applications`.
2. Click **Open Anyway** in System Settings > Privacy & Security.
3. Follow the setup screen to free Command-Space from Spotlight.

## Keys

| Key           | Action                       |
| ------------- | ---------------------------- |
| Command-Space | Open or close the launcher   |
| Up and Down   | Move the selection           |
| Return        | Open the selected app        |
| Escape        | Close the launcher           |
| Command-Q     | Quit while the panel is open |

## Build from source

Install Xcode and [Nix](https://nixos.org), then run:

```sh
nix develop --command just install
```

## Licence

Licensed under the [EUPL 1.2](LICENSE).
