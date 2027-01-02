# Galva

> **Not ready for real use.** It is here to test Zinc and RVE.

A motion graphics editor for Linux, laid out like After Effects and written from scratch in Zinc.
[RVE](https://github.com/writezinc/rve) draws the interface. It is early: keep copies of work that matters.

![One of the examples open in Galva](screenshot.png)

## Download

[Releases](https://github.com/writezinc/galva/releases) have a Linux x86-64 build, made on Debian 13. It needs
SDL 3.2 or newer, Pango with Cairo, Fontconfig, and `ffmpeg` with `ffprobe` from your system. Unpack it and start
`galva/galva`.

## Run from source

You need [Zinc](https://github.com/writezinc/Zinc) installed, and [RVE](https://github.com/writezinc/rve),
its UI library, cloned next to this repository:

```sh
git clone https://github.com/writezinc/rve
git clone https://github.com/writezinc/galva
cd galva
```

Galva runs on Linux only: its render workers are forked copies of the editor, which Windows cannot do.

It needs SDL 3.2 or newer, Pango with Cairo, Fontconfig, and `ffmpeg` with `ffprobe` for video, images,
sound and export.

```sh
zinc build --offline . -O3 --native
build/galva
```

Start it from the repository folder, or set `GALVA_ASSETS` to the full path of the `assets` folder. Pick one of
the three example projects on the start screen to have something to play with.

## What it does

- Layers for text, shapes, video, images, sound, solids, nulls, cameras, lights and other compositions,
  with parents, track mattes, blend modes, masks, time remapping and motion blur
- Keyframes with a graph editor, motion paths, and expressions such as `wiggle(2, 30)` or `loopOut()`
- Markers with words, a length and a color on the ruler or on a layer. Expressions can read them, and
  everything snaps to them
- Layers can run backwards, slower or faster, and stop on one frame
- Texts whose letters can each look different, in font, size and color
- Text animated by letter, word or line, also along a circle or any path you draw, and shapes that trim,
  repeat, round and wiggle, with strokes that grow thin or wave
- 3D layers seen by a camera with depth of field, lit by point, spot, parallel and ambient lights, with soft
  shadows and layers that pass through each other
- Motion tracking: points follow spots through a video, and what they find moves another layer, holds a shaky
  picture still, or pins a layer between four corners
- *Animation → Steady the shot* takes the shaking out of a video by itself, without any points
- Effects for blur, color, light, distortion, keying and transitions, and ready animations to drop on a layer
- After Effects projects (`.aep` and `.aepx`) open like Galva's own, with their compositions, layers, keyframes, markers,
  masks, mattes, texts and shapes. What Galva does not know is named in a message
- Lottie animations (`.json` and `.lottie`) come in as compositions with real layers, shapes, keyframes and
  expressions, so they can be changed and exported like anything else
- Export to MP4, WebM, ProRes, GIF, PNG pictures and WAV

It is easy on memory. With every preview frame ready, the examples and a Full HD video project took
120 to 420 MB in our tests, all processes together, and an empty window about 30 MB.

## Keys worth knowing

| Key | Action |
| --- | --- |
| Space | Play or stop |
| Ctrl+Space | Find any command |
| P, S, R, T, A | Show position, scale, rotation, opacity, anchor point |
| U | Show everything with keyframes |
| Alt + click on a stopwatch | Write an expression |
| J, K | Previous and next keyframe or marker |
| Shift+8 | Add a marker, also while playing; with layers selected, on them |
| F9 | Easy ease |
| G | Graph editor |
| Ctrl+R | Rulers; drag guides out of them |
| Ctrl+Shift+D | Split the layer |
| Ctrl+Alt+T | Add a track point |
| Ctrl+M | Export |
| F1 | All the others |

## Without a window

```sh
build/galva example 2 orbit.galva
build/galva render orbit.galva orbit.mp4 --size half
build/galva frame orbit.galva 120 picture.png
build/galva render animation.json animation.mp4
```

## With Claude and other assistants

`galva mcp` is an [MCP](https://modelcontextprotocol.io) server: an assistant can build compositions, animate,
add effects, track, look at frames and export. For Claude Code:

```sh
claude mcp add galva -- /full/path/to/build/galva mcp
```

*Settings → Assistants* copies this line with the right path in it.

Programs with a settings file want the same as JSON:

```json
{ "mcpServers": { "galva": { "command": "/full/path/to/build/galva", "args": ["mcp"] } } }
```

If a Galva window is open, the assistant works in it and you see every change; each one is a step you can undo.
Without a window it works on a project of its own until it saves it. `galva mcp film.galva` keeps it to that one
project. Only programs of the same user can reach the window, and *Settings → Assistants* closes it to them.

The assistant can read media files and write exports and projects anywhere you can. It is told not to replace
files or drop unsaved work without asking you, and Galva refuses both unless it says that it did.

## Not there yet

- After Effects plugins, and pattern overlays
- WebP files that move: FFmpeg does not read them, so save them as a video or a GIF first
- Tests on real graphics cards, Wayland and sound devices; so far it ran on a virtual screen

[CHANGELOG.md](CHANGELOG.md) lists what came when. [ARCHITECTURE.md](docs/ARCHITECTURE.md) says how it is built. `tests/run.sh` runs the tests.

The fonts in `assets/fonts` (Inter, Anton, Bowlby One) come with their licences, the SIL Open Font License.

Licensed under [MIT](LICENSE); bundled fonts are listed in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
