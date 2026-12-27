<img src="docs/icon.png" width="96" alt="">

# Nailmark

A tiny whiteboard for Windows that opens almost instantly. Written in [Blood](https://github.com/anomalyco/blood).

![A diagram drawn in Nailmark: labelled shapes joined by arrows, a cloud, a cylinder, a star, some of them turned, marker and pen](docs/nailmark.png)

**[Download the latest version](https://github.com/crz-dev/nailmark/releases/latest)** for Windows 10 or 11 (x64). It is one small program that needs nothing else installed.

> Early experiment: one window, showing one board at a time.

> Nailmark was called lyne up to 0.9. [What happens to your boards](#coming-from-lyne)

- **Out of your way.** Eight tools, one menu, and only the options that matter for what is picked. Right-click anything for what can be done with it, and press `?` for every shortcut.
- **Quick tools.** Press `Q` for tools at the pointer, `Ctrl K` to search commands, or `Tab` to hide and restore the bars. Click the zoom percentage and enter a value from 10 to 2000, then press Enter. `Ctrl 0` returns to 100%.
- **Try a style.** Hover over a swatch, fill, line or stroke weight to preview it on selected shapes. Click to apply it. Use **Copy style** and **Paste style** in command search to transfer a selection's style.
- **Ink that keeps up.** The line always ends exactly under the pen, and takes about 0.13 ms to redraw per movement with 1,000 shapes on the board. Pen pressure sets the width; with a mouse, speed does.
- **Draw and hold.** Sketch a rough circle, box, diamond, triangle, line, curve or arrow with the pen, keep still for half a second, and it becomes a proper one. Keep holding and drag to size it. One undo brings your own line back.
- **Shapes with character.** Rectangles, ellipses, diamonds, triangles, hexagons, stars, clouds, cylinders and speech bubbles, each drawn as one confident pen line. Or choose clean or dashed.
- **Arrows that stick** to shapes and follow them around, and bend by their middle. Choose **Style → Path** for a bend, right angles, or a freehand path. With freehand selected, drag a curve or spiral and release to place the arrowhead.
- **Words on arrows.** Double-click an arrow and type. The line makes room.
- **Lines up and spaces out** what is picked: right-click, then "Line up", or `Ctrl` `Shift` and an arrow key.
- **Any colour.** Eight that suit both themes are at hand. Behind the ring next to them are 72 more, and room to type or paste a code.
- **Turn anything** by the round handle above it. Right angles catch gently, labels turn along and arrows stay attached.
- **Post-its.** Press `N`, click and type. The words get smaller to fit the note, and arrows stick to it.
- **Pictures.** Paste a screenshot, drop files on the window or press `I`. Pictures can be sized, cropped, turned and drawn on, and are kept inside the board.
- **Falls into line.** What you move or resize catches on the edges and middles of what is around it, and on equal distances. Hold `Ctrl` to place it freely.
- **Frames.** Press `F` and drag around a part of the board, then type its name. What is inside moves along, and each frame can be saved or copied as a picture by itself. "Save every frame" writes them all: one picture each, or one PDF with a page for each.
- **A library of your own shapes.** Right-click anything and choose "Add to library". `B` shows what you kept, on every board: click one to put it down. Excalidraw's `.excalidrawlib` files can be added to it.
- **Excalidraw, both ways.** Open or drop an `.excalidraw` file and it becomes a new board. The file itself is left as it was. `Ctrl` `E` saves as one too, with arrows still attached and labels, frames and pictures in place.
- **Handwritten text and labels**, sharp at every zoom, with emoji in colour. While editing, double-click a word to select it. Use `Ctrl` `Z` and `Ctrl` `Y` to undo and redo typing, pastes and deletions. Once you finish, the whole edit is one undo step on the board.
- **Laser pointer.** Press `K` to point at things with a glowing line that fades away.
- **Lock** what should stay put with `Ctrl` `L`, and draw over it freely.
- **Opens in about 35 ms** to a visible window (median of 10 launches, Ryzen 5 5500, Windows 11), from a program of about 1.7 MB that uses about 24 MB of memory and no CPU while idle.
- **Saves by itself.** Close it and it reopens where you left off: drawing, view, tool and window.
- **As many boards as you like.** Name one to keep it in a file of your own, where it goes on saving itself. Double-click the file to open it again. Copied shapes can be pasted into another board.
- **Find any board.** `Ctrl` `F` shows them all as small pictures. Type to search their names and the words on them, including your handwriting and the words in screenshots and photos. Right-click one to rename or delete it.
- **Links between boards.** Right-click a shape and choose "Link to a board". A small button next to it opens that board, and `Alt` `←` goes back. A link still works after its board is renamed.
- **Old boards come back.** A blank board shows one you haven't touched for a while. Click it to open it, or just draw and it is gone.
- **A sketch from anywhere.** `Ctrl` `Alt` `D` opens a blank board, whatever program you are in.
- **Draw on your screen.** `Ctrl` `Alt` `G` lets you drag over a part of the screen, which lands on a new board with the pen ready.
- **Draw over anything.** `Ctrl` `Alt` `F` puts a sheet of glass over the screen, on top of whatever is running, also a video or a call. Press `V` to use what is below and `P` to go on drawing. `Esc` takes it all away, and `Ctrl` `S` keeps the screen with your drawing on a new board.
- **Present your frames.** `F5` shows them one after the other over the whole screen. Click or press `Space` to go on, drag to point with the laser, or press `P` to draw.
- **Go back in time.** The clock next to undo and redo opens a slider: drag it left and the board goes back step by step, drag it right and it all returns. Nothing is lost until you draw something new.
- **Watch it being drawn.** "Replay the drawing" in the menu draws everything again, line by line, and saves that as an MP4 video in 1080p.
- **Scratch it all out.** "Clear the board" in the menu drags five nails down the board, and the drawing falls off in strips. What is locked stays, and one undo brings everything back.
- **Saves pictures.** `Ctrl` `E` writes what is selected, or the whole board, as PNG, SVG, PDF or Excalidraw. SVG and PDF stay sharp at any size.
- **Feels alive.** Shapes fade as they come and go, lists slide open, buttons give a little, a rough sketch melts into its proper shape, and a flicked view glides on. It all follows the animation setting in Windows, and drawing never waits for it.
- **Light and dark.**

![A flow chart with square arrows, words on them, and the panel with more colours](docs/diagram.png)

![Two frames with names, and the list for one of them: rename, save or copy as a picture](docs/frames.png)

![A frame shown over the whole screen, with the keys for it at the bottom](docs/show.png)

![A red ring, an arrow and some words drawn on top of another program's chart, with Nailmark's bar above](docs/over.png)

![A replay half way through: one frame is drawn, the other is still to come](docs/replay.png)

![The library: six kept shapes with their names, under a search box](docs/library.png)

![The menu under the board's name, on a light board with a dot grid](docs/menu.png)

![All boards as small pictures under a search box, with the list for one of them](docs/finder.png)

![Searching for "plumber" finds a handwritten note and a picture of a bill](docs/search.png)

![A board with three boxes, each with a small button that opens another board](docs/link.png)

![A blank board, with a drawing from three weeks ago under the hints](docs/memory.png)

![Picking a part of the screen: what is dragged over stays bright, the rest goes dark](docs/snip.png)

![Post-its joined by an arrow, emoji in text, and the laser pointer](docs/notes.png)

![Above, rough shapes drawn with the pen; below, the same ones after holding still](docs/hold.png)

![A photo with a handwritten note, and three boxes being lined up with equal distances](docs/photo.png)

| Light | Ink at 230% |
|---|---|
| ![The same diagram in the light theme](docs/light.png) | ![Loops, a zigzag, quick dashes, dots and a heart, zoomed in](docs/ink.png) |

## Controls

The numbers are all you need: `1` to `8` are the tools on the bar, from left to right, and `8` opens more tools with numbers of their own. `Ctrl` with a letter is for the board: everything in the menu has one. In any list the arrow keys and `Enter` work too. The other letters are there if you like them.

| Tool | Key | | Action | Input |
|---|---|---|---|---|
| Select | `1` or `V` | | Move around | `Space` + drag, middle-button drag, or scroll |
| Pen | `2` or `P` | | Zoom | `Ctrl` + scroll, `Ctrl` `+` / `-` |
| Shapes | `3` or `S`, and `3` again for the next one | | 100%, fit everything | `Ctrl` `0`, `Ctrl` `1` |
| Arrow | `4` or `A` | | Undo, redo | `Ctrl` `Z`, `Ctrl` `Y` |
| Text | `5` or `T` | | Copy, cut, paste, duplicate | `Ctrl` `C`, `X`, `V`, `D` |
| Post-it | `6` or `N` | | Copy as a picture | `Ctrl` `Shift` `C` |
| Eraser | `7` or `E` | | Delete, select all | `Del`, `Ctrl` `A` |
| More tools | `8` | | Group, ungroup | `Ctrl` `G`, `Ctrl` `Shift` `G` |
| Rectangle, ellipse | `R`, `O` | | To front, to back | `]`, `[` |
| Diamond, line | `D`, `L` | | Write on a shape or arrow | Double-click, or `Enter` |
| Marker | `M` | | Nudge | Arrow keys, with `Shift` for more |
| Hand | `H` | | Dots, light or dark theme | `Ctrl` `.`, `Ctrl` `T` |
| Add a picture | `I` | | New board, open a board | `Ctrl` `N`, `Ctrl` `O` |
| | | | All boards, search | `Ctrl` `F` |
| Laser pointer | `K` | | Back from a linked board | `Alt` `←`, or the back button of the mouse |
| | | | History, replay | `Ctrl` `H`, `Ctrl` `R` |
| | | | Clear the board | `Ctrl` `Del` |
| | | | Lock, unlock | `Ctrl` `L` |
| Frame | `F` | | Rename, delete a board or a kept shape | `F2`, `Del` |
| Library | `B` | | Crop a selected picture | `C`, then `Enter` |
| | | | Line up left, right, top or bottom edges | `Ctrl` `Shift` + arrow key |
| Present frames | `F5` | | Name and save, save as | `Ctrl` `S`, `Ctrl` `Shift` `S` |
| All shortcuts | `?` or `F1` | | Save as PNG, SVG, PDF or Excalidraw | `Ctrl` `E` |
| | | | Turn | Drag the round handle |

While drawing or resizing, `Shift` keeps proportions and snaps lines and turning to steps of 15 degrees. `Alt` draws from the middle, or leaves a copy behind when moving. `Ctrl` while moving or resizing turns off snapping.

## Build

You need Windows 10 or 11 on x64, Blood 0.0.22, Clang 16 or newer with `lld-link`, and the Visual Studio C++ Build Tools. Put Clang on `PATH` or set `BLOOD_CC` to `clang.exe`.

```powershell
pwsh tools/build.ps1     # builds build\nailmark.exe
blood test               # runs the tests
pwsh tools/measure.ps1   # measures launch time, memory and idle CPU
pwsh tools/autosave-test.ps1   # checks saving in real windows, in a temporary folder
pwsh tools/boards-test.ps1     # names, opens and switches boards through the real Windows dialogs
pwsh tools/capture-test.ps1    # picks parts of the screen, and renames boards; -Bin also deletes two, which stay in your Recycle Bin
pwsh tools/export-test.ps1     # saves pictures through the real Windows dialog, in a temporary folder
pwsh tools/photos-test.ps1     # adds pictures and opens Excalidraw files in real windows
pwsh tools/hold-test.ps1       # draws rough shapes and holds still, at the pace of a hand
pwsh tools/find-test.ps1       # links, old boards, and the search through handwriting and pictures, in real windows
pwsh tools/share-test.ps1      # frames, the library and saving for Excalidraw, in real windows
pwsh tools/show-test.ps1       # presents frames, makes a video and draws over the screen, in real windows
pwsh tools/window-test.ps1     # minimises, fills the screen, restores and closes with Nailmark's own window controls
pwsh tools/move-test.ps1       # brings over boards from lyne, as Nailmark was called before
pwsh tools/paste-test.ps1      # pastes pictures, in a window station with a clipboard of its own
pwsh tools/imports.ps1   # checks that nailmark.exe only needs what comes with Windows
pwsh tools/release.ps1 0.9.0   # packs nailmark.exe and its installer into a zip
pwsh tools/demo.ps1      # draws in a real window and saves pictures of it
pwsh tools/icon.ps1      # draws app\nailmark.ico
pwsh tools/ink.ps1       # draws handwriting at different speeds, to judge the ink by eye
```

## Install

[Download the zip](https://github.com/crz-dev/nailmark/releases/latest) and extract it. `nailmark.exe` runs as it is. `Install.cmd` also adds it to the Start menu, sets up the three shortcut keys and has `.nail` files open with it, and `Uninstall.cmd` undoes that. Nailmark isn't signed, so Windows may warn about it the first time. Antivirus programs sometimes mistake small unsigned programs for harmful ones: Microsoft Defender did so with one development build of 0.3.0, on a machine-learning guess. If that happens to a download, please open an issue rather than switching protection off.

From a build of your own:

```powershell
pwsh tools/install.ps1              # copies the built nailmark.exe to %LOCALAPPDATA%\Programs\Nailmark and has .nail files open with it
pwsh tools/install.ps1 -StartMenu   # also adds it to the Start menu, with the shortcut keys
pwsh tools/install.ps1 -SketchKey 'Ctrl+Alt+J' -ScreenshotKey '' -OverKey ''   # chooses the keys; '' is none
pwsh tools/install.ps1 -Remove      # undoes all of that, and leaves your boards alone
```

All of this is for your user only and needs no administrator rights. Run it again after building a newer version.

### Shortcut keys

`Ctrl` `Alt` `D` for a new sketch, `Ctrl` `Alt` `G` for a part of the screen and `Ctrl` `Alt` `F` to draw over it belong to three Start menu entries, "Nailmark sketch", "Nailmark screenshot" and "Nailmark over". Windows itself listens for them, so nothing of Nailmark runs in the background. To change or turn off a key, find the entry in the Start menu, choose "Open file location", then right-click it, "Properties", "Shortcut key". Installing again keeps your choice. If a key already types a character on one of your keyboards, `Install.cmd` leaves it alone and says so. The same works without the keys: `nailmark.exe -new`, `nailmark.exe -snip` and `nailmark.exe -over`.

## Layout

| Folder | Contents |
|---|---|
| `app/` | The window: direct Win32 calls, input, text and files |
| `board/` | Shapes, hand-drawn outlines, ink smoothing, editing, toolbar and the save format, with no OS calls |
| `ink/` | The software renderer |
| `bench/` | Times drawing and full redraws at 3440x1440 |

## Where boards are saved

A board with a name is saved in the file you chose. Others go in `%LOCALAPPDATA%\Nailmark` as `board.nail`, `board-2.nail` and so on, which is where `Ctrl` `O` starts from when the current board has no name. A background writer saves changes a moment after you make them. Moving the view or choosing a tool alone waits until you save, switch boards or close the window. A new save replaces the old one only once it is complete. If an unnamed board is ever damaged, Nailmark keeps it as `board-unreadable-1.nail` and starts a new one. If Nailmark detects that another program changed the file, it pauses autosave. Use `Ctrl` `Shift` `S` to save your work under another name. If the board can't be saved on close, Nailmark saves a recovery copy in its own folder and shows its location at the next launch. If that fails too, the board stays open. Kept shapes are small boards in its `library` folder. What Nailmark read in handwriting and pictures is in `words.txt`, so nothing is read twice. It can be deleted at any time, and Nailmark reads again. Set `NAILMARK_DATA` to use another folder.

## Coming from lyne

The first time Nailmark starts, it copies the boards and the library in `%LOCALAPPDATA%\lyne` to its own folder. The originals stay where they are, so you can delete that folder once you are happy. Boards you named yourself stay in their own `.lyne` files, which open and save as before. New boards end in `.nail`; the format is the same.

Installing Nailmark replaces an installed lyne and keeps your shortcut keys. Close lyne first.

## Known limits

- Draw and hold knows triangles with two even sides, and leaves shapes under about 40 pixels alone, as those are mostly handwriting.
- The board finder shows boards in Nailmark's own folder and named ones that Nailmark has opened. Deleted boards go to the Recycle Bin.
- Square arrows go around the two shapes they join, but not around others in between.
- Colours outside the palette look the same in both themes, so a very dark one is hard to see on a dark board.
- Handwriting and pictures are read by what comes with Windows, on your PC and nowhere else, and only while All boards is open. It works for the languages you have installed in Windows, and best with clear writing in level lines.
- A link can only find boards that All boards shows. If you move a named board to another folder, open it once from there.
- Boards saved by 0.8 or later can't be opened by older versions.
- Drawing over the screen covers the display the mouse is on, and not programs that take the whole screen for themselves, such as some games.
- A replay goes in the order things were made, at an even pace, and takes 20 seconds at most. What was erased or changed on the way isn't in it.
- Videos have no sound and need the media features of Windows, which its N editions leave out until you add them.
- Undo and redo stay in memory for up to five recently visited boards, with an estimated 32 MiB shared budget. Large histories may be shortened or dropped. Closing Nailmark or opening a changed version of a file clears its history.
- Nailmark checks the file size and last write time before replacing a board. Changes that preserve both can go undetected.
- Full redraws at 3440x1440 take about 3 ms with 1,000 shapes on screen, and about 19 ms with 10,000.
- Text uses the Segoe Print font that comes with Windows, and other Windows fonts for Chinese, Japanese and Korean. Right-to-left scripts are not supported.
- Emoji made of several joined ones, such as families, flags and skin tones, show as their parts or plain.
- In SVG and PDF files, letters are outlines, so their text can't be selected or searched.
- Pictures can be up to 40 MB each, and those above 16 megapixels are shown at half size or less. The formats are the ones Windows can read, which leaves out SVG. In an Excalidraw file, those show as an empty frame.
- Excalidraw drawings take on Nailmark's look: its eight colours, three line widths and its own handwriting. Elbow arrows stay arrows and find their own way. Others with several corners become ink that ends in an arrow.
- Frames can't be turned, and what sticks out of one is cut off only in the saved picture. A shape belongs to a frame when its middle is inside.
- In a file saved for Excalidraw, shapes it doesn't have, such as stars, clouds and cylinders, become closed lines. They look the same, but come back into Nailmark as lines.
- While panning or zooming on a busy board or a large photo, Nailmark can show a softer preview. The full detail returns when the view stops.
- While a window edge is being dragged, new space stays blank until you let go.

## License

[MIT](LICENSE)
