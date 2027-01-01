# Filming on Screen

The normal way for a desktop app. `scripts/stage.sh` brings the app to the front, moves the Mac’s real pointer and records, so hover states, menus and popovers are all in the film. Afterwards the app that was in front and the pointer go back to where they were.

## 1. Start the right copy

The one with made-up data, from the demo branch or a dev build with its own bundle ID. **Never the copy the person uses every day**: the clicks are real, and so is what they would show. For Light Mode on one launch only: `-NSRequiresAquaSystemAppearance YES`.

An app that needs more than that to run, such as a system extension or an account, can be filmed as a small copy made from its real sources and made-up data: section 1 of [background-filming.md](./background-filming.md), with an ordinary window instead of Backstage.

Start it without bringing it to the front (`open -g`).

## 2. Prepare without touching the screen

```bash
stage.sh com.example.app list              # every name in the window, and its place
#    153   116  AXButton  Block
stage.sh com.example.app still still.png   # the window as it will be in the film
```

Instead of a bundle ID, a process ID works too.

## 3. Write the story

One line for each thing the hand does. [examples/story.txt](../examples/story.txt) is a whole one.

| Line | What it does |
| :--- | :--- |
| `window 820 620` | The size. The window goes to the lower middle of the screen, where menus at its bottom open upwards, into the picture |
| `pointer 640 560` | Where the pointer begins. A loop has to end there |
| `1.6 click "Block"` | Clicks at 1.6 s. The pointer sets off early enough, and rests a quarter of a second first |
| `1.6 click 153 116` | The same with a place. Needed when several things have that name |
| `3.0 move 700 330` | Has arrived at 3 s |
| `3.6 scroll 240` | Scrolls what is under the pointer, for about a second. A minus goes up |
| `8.0 end` | The last line |

- A name is looked up right before the pointer leaves, also in a menu that is open. So a menu is two clicks: the button, then the entry. Leave them about 1.3 s apart.
- A way takes 0.46 to 0.88 s. If the log says `late by`, there was too little time before that step.
- **Click beside the words, not on them.** The arrow covers about 12 by 18 points to the lower right of its tip, and people have to read what is pressed. Take the lower right edge of a button, and the empty end of a menu entry. A name clicks the middle, so give a place for a button that matters.
- A move sets off when the step before it has ended and takes up to 0.9 s. A scroll right after one waits for it.
- macOS takes half a second to close a menu. What the click did is only visible after that, so end later.
- Move the pointer off a list before people read it, or a row stays lit under it. When that’s the point, leave it there.

## 4. Take it

Say first that the screen is yours for so many seconds. Then:

```bash
stage.sh com.example.app story.txt raw.mov
# 0.495 start
# 2.102 click 153 116
```

The times are those of `raw.mov`. Begin the frames at `start`, and take that away from the others for the film file: this click is at `1.607`.

It ends by itself, without another click, when somebody moves the mouse or something else lies over the app. Then ask before you begin again.

## What it needs

- **Accessibility and Screen Recording** for the app it runs in, such as the terminal. macOS asks for them, and only the person can allow it.
- **A Retina display**, and the whole window on it.
- A panel that belongs to macOS, such as the one for opening a file, isn’t in the picture. Nor is a menu that opens outside the window.
- It can’t type. Leave that step out, or begin with the text already there.
