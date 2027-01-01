# Filming in the Background

The exception, for when the person needs their screen meanwhile, or asked that nothing comes to the front. It has no hover and no menus, so otherwise [film on screen](./filming-on-screen.md).

It needs a native macOS app you can build. The filming copy shows the app’s own views in a window behind everything and clicks itself from inside. Nothing comes to the front, the person’s pointer stays where it is, and every take is the same.

## 1. Make the filming copy

A second small program, compiled from **the app’s real sources** plus [Backstage.swift](../scripts/Backstage.swift) and a `main.swift` in place of the app’s `@main` file. Never a rebuilt interface, and never any of this in the app that people get.

```swift
import SwiftUI

Backstage.show(MainView(store: store), width: 820, height: 560)   // the app’s own view, with made-up data
Backstage.play {
    await Backstage.at(1.6); await Backstage.click(120, 200)        // seconds of the story, points from the top left
    await Backstage.at(3.2); await Backstage.scroll(300)
}
```

```bash
swiftc -O -swift-version 6 -default-isolation MainActor App/Sources/**/*.swift Backstage.swift main.swift -o filming-copy
```

- Leave the app’s `@main` file out. An app with packages or assets needs them too: build those first, or add a second target to the project on the demo branch.
- **Its own bundle ID**, when it is a bundle, so settings and Keychain aren’t the real app’s. `take.sh` also gives it an empty home folder. Check that it can’t reach real data or real services before you start it.
- **Same traffic every time:** a random generator with a fixed seed, and times relative to the start.

## 2. Find out where things are

Start it by hand, type a line, and take a still of the window after it:

```bash
./filming-copy            # says "window 18684". then type: 120 200   scroll 240
screencapture -x -o -l18684 still.png      # twice the size: divide by 2 for points
```

Write those places into the story. A click is a real one, so it also shows whether the button works there.

## 3. Take it

```bash
scripts/take.sh ./filming-copy 12 raw.mov
# 0.473 start
# 2.075 click 120.0 200.0
```

The times are those of `raw.mov`. Begin the frames at `start`, and take that away from the other times for the film file: this click is at `1.602`.

`still.png` beside it has the real window buttons, for `patches` ([why](./macos-capture-tips.md)).

## What it can’t do

- **Hover.** SwiftUI ignores a pointer that isn’t there. If the app marks a row in the same way for the arrow keys, set that selection when the drawn pointer arrives.
- **Menus and popovers** open in windows of their own, which aren’t in the picture. Choose a step without one, or film that app on screen.
- **Two things at once.** A click only waits for its own button, so give animations the time they need with `at`.
- The first run asks for the Screen Recording permission for the terminal. The person has to allow it.
