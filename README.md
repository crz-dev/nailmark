<div align="center">

<img src="docs/icon.png" width="112" alt="Five white fingernails and the marks they leave on black">

# Nailmark

**For thoughts that won't stop scratching.**

A tiny whiteboard for Windows. Opens in 37 ms, weighs 1.9 MB, and is written in Blood.

[**Download for Windows**](https://github.com/crz-dev/nailmark/releases/latest/download/Nailmark-Setup.exe) · [All downloads](https://github.com/crz-dev/nailmark/releases/latest) · [Guide](docs/GUIDE.md)

![A diagram drawn in Nailmark on a black board: labelled shapes joined by arrows, a cloud, a star, a spiral and a yellow note](docs/nailmark.png)

</div>

## What it is

Press a key, and there is a black board. Scratch something into it. Close it, and it is still there next time.

- **Draw by hand.** Ink that ends exactly under your pen or mouse, with pen pressure.
- **Hold still, and it gets neat.** Sketch a rough box, circle or arrow, keep still for half a second, and it becomes a proper one.
- **Diagrams.** Arrows stick to shapes and follow them around. There is text, post-its, pictures, frames and a library of your own shapes.
- **Draw on your screen.** Grab a part of it, or draw right over whatever is running.
- **Nothing to save.** Every board saves itself. Undo, or drag the history slider back in time.
- **Search your handwriting.** All boards at a glance, found by what is written or pictured on them. It is read on your PC and nowhere else.
- **Take it with you.** Save as PNG, SVG, PDF, Excalidraw, or a video of the board drawing itself.

| Sketch it, then hold still | All your boards |
|---|---|
| ![Rough hand-drawn shapes turn into neat ones](docs/hold.gif) | ![Six boards shown as small pictures under a search field](docs/finder.png) |

And when you are done, clear the board the way the name suggests.

<div align="center">

![Five nails scratch down the board, and the drawing falls off in strips](docs/clear.gif)

</div>

## Written in Blood

That is the name of the language. [Blood](https://github.com/anomalyco/blood) is a new and very fast language that compiles to a plain Windows program.

All of Nailmark is made with it: the window, the ink, the letters, every pixel of the interface, and even the setup. There is no browser inside, no framework, and no graphics driver to wake up. That is why it is so small, and why it opens so fast.

| | |
|---|---|
| From start to a window on screen | **37 ms** |
| Program size | **1.9 MB** |
| Memory with a new board open | **23 MB** |
| CPU while you think | **0%** |
| Running in the background after you close it | **Nothing** |

Median of 15 launches on a Ryzen 5 5500 with Windows 11. `tools/measure.ps1` measures yours.

## Install

<img src="docs/setup.png" width="432" align="right" alt="The setup: a small black window with one Install button">

1. Download [**Nailmark-Setup.exe**](https://github.com/crz-dev/nailmark/releases/latest/download/Nailmark-Setup.exe).
2. Open it and press **Install**.
3. There is no step three. It takes under a second, and your board opens.

It is for Windows 10 and 11 (x64), needs no administrator rights, and downloads nothing else. Run a newer setup to update, and remove it like any other app under **Settings → Apps**. Your boards stay either way.

Would you rather not install? [nailmark.exe](https://github.com/crz-dev/nailmark/releases/latest/download/nailmark.exe) is the whole program by itself.

> Nailmark isn't signed yet, so Windows may say that it protected your PC. If you trust it, choose **More info**, then **Run anyway**.

<br clear="right">

## Open it with a key

Setup gives you three, and they work from anywhere in Windows:

| Key | |
|---|---|
| `Ctrl` `Alt` `D` | A blank board |
| `Ctrl` `Alt` `G` | Draw on a part of your screen |
| `Ctrl` `Alt` `F` | Draw over everything on your screen |

**To choose your own key:**

1. Press `Win`, type **Nailmark sketch**, right-click it and choose **Open file location**.
2. Right-click **Nailmark sketch**, then **Properties**.
3. Click in **Shortcut key**, press the keys you want, and choose **OK**.

The entries **Nailmark screenshot** and **Nailmark over** work the same way.

**Without the setup:** right-click the desktop, choose **New → Shortcut**, and enter the path to `nailmark.exe` followed by `-new`. Then set its key in the same way. `-snip` and `-over` do the other two.

### Why is there no "keep running in the background"?

Because it would have nothing to do. Programs hide in the background when they are slow to open. Nailmark opens in 37 ms, and a blink takes at least 100. So when you close it, it is really gone, and it is back before you notice.

Windows itself listens for the keys. Nothing of Nailmark is awake.

## The keys inside

| Key | | Key | |
|---|---|---|---|
| `1` to `8` | The tools, from left to right | `Ctrl` `F` | All boards |
| `Space` + drag | Move around | `Ctrl` `H` | History |
| `Ctrl` + scroll | Zoom | `Ctrl` `T` | Light or dark |
| `Ctrl` `Z`, `Ctrl` `Y` | Undo, redo | `Ctrl` `Del` | Clear the board |
| `Ctrl` `E` | Save as a picture | `F1` | All the others |

There is a light theme too, for those who aren't afraid of the sun.

![The same diagram in the light theme](docs/light.png)

## More

- [The guide](docs/GUIDE.md): everything it does, every key, where boards are kept, known limits, and how to build it.
- [Issues](https://github.com/crz-dev/nailmark/issues): something is broken, or missing.
- [MIT License](LICENSE).
