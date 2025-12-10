# Pomo Duck 🦆

A cute, pixel-art styled Pomodoro timer for macOS that lives in your menu bar.

![Pomo Duck Demo](Sources/Resources/readmd.gif)

## Features 🌟

- **Always Ready**: Lives in your macOS Status Bar (Menu Bar) for quick access.
- **Cute Companion**: Features a charming walking duck animation that walks when the timer is running!
- **Pixel Art Aesthetic**: Retro-styled UI with custom pixel fonts and blocky buttons.
- **Focus Modes**: Easily switch between **Focus**, **Short Break**, and **Long Break** timers.
- **Unobtrusive**: Appears as a floating widget that stays on top when you need it, and hides away when you don't.
- **Native & Lightweight**: Built with SwiftUI and AppKit, optimized for macOS.

## Installation 📦

1. Download the `Pomo Duck.app`.
2. Drag it into your **Applications** folder.
3. Double-click to launch.
4. Look for the **White Duck Icon** in your menu bar (top right of screen).
    - _Note: The app is hidden from the Dock to keep your workspace clean._

## How to Use 🎮

- **Show/Hide Timer**: **Left-click** the duck icon in the status bar.
- **Quit App**: **Right-click** the duck icon in the status bar and select "Quit Pomo Duck".

## Building from Source 🛠️

If you want to build it yourself:

1. Clone the repository.
   ```bash
   git clone https://github.com/yourusername/pomo-duck.git
   cd pomo-duck
   ```
2. Run the packaging script (requires Swift installed):
   ```bash
   chmod +x package.sh
   ./package.sh
   ```
3. The built application will be at `Pomo Duck.app` in the project folder.

## Tech Stack 💻

- **Language**: Swift 5.9+
- **Frameworks**: SwiftUI, AppKit, WebKit (for GIF rendering)
- **Platform**: macOS 14+ (Sonoma)

---
*Created with ❤️ by Antigravity*
