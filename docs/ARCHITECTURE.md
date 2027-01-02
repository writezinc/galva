# How Galva is built

Galva is a motion graphics editor for Linux: compositions, layers, keyframes,
masks, mattes, effects, expressions, 3D layers and a camera, text styles, text animators,
video, images and sound, laid out like After Effects. It is written in Zinc and
draws its interface with RVE.

```
           editor process                        render workers (one per core)
  RVE stage  ->  kit  ->  panels                 model (a copy of the project)
                   |                             value, space, render
                session  ->  model --- text --->  vector, type, fx, media
                   |                                    |
                engine  <------- finished frames in shared memory
```

The editor never renders. It publishes the project as text in shared memory,
asks for frames, and shows the ones that come back. A worker that crashes is
started again; the editor and the unsaved work stay.

## Modules

| File | What it does | Uses |
| --- | --- | --- |
| `catalog.zn` | Every property there is, with names, limits and defaults | |
| `fx_specs.zn` | The same for effects | catalog |
| `model.zn` | The project, keyframes, text form, slots | catalog, fx_specs |
| `shared.zn` | Shared memory, locks, processes, giving memory back | |
| `json.zn`, `unzip.zn` | JSON, and taking files out of a zip | shared |
| `pix.zn` | Pictures: 4 ints a pixel, premultiplied, 8192 is full | shared |
| `value.zn` | Values over time including expressions | model |
| `space.zn` | Matrices: parents, 3D, camera, motion blur times | value |
| `vector.zn` | Shapes, path modifiers, strokes, masks | value, pix |
| `type.zn` | Text layout, styles and animators | value, pix, vector |
| `fx.zn` (and `fx_*.zn`) | Effects | value, pix |
| `media.zn` | Reading images, video and sound with ffmpeg | model |
| `aep.zn` | Reading After Effects projects, into the JSON that `lottie.zn` takes | json |
| `aepx.zn` | The XML form of an After Effects project, turned into the bytes of an `.aep` | |
| `lottie.zn` | Turning Lottie animations and After Effects projects into compositions | aep, aepx, value, media, json, unzip |
| `lamps.zn` | Lights and shadows on layers with depth | value, space, pix |
| `pile.zn` | Which layer with depth lies in front, cut where they meet | space, pix |
| `shelf.zn` | Finished pictures of layers that all workers share | pix, shared |
| `render.zn`, `blend.zn` | A finished frame from a composition | all above |
| `squeeze.zn` | Packing finished frames without loss | |
| `finder.zn` | Finding a small piece of one picture in another | pix |
| `track.zn` | Following track points in a process of its own | finder, render |
| `calm.zn` | Finding by itself how the camera moved, in processes of its own | render |
| `latch.zn` | Using what was found: follow, hold still, corner pin | track, space |
| `sound.zn` | Mixing the sound of a composition | value, media |
| `rects.zn` | Sizes of texts and shapes for expressions | value, vector, type |
| `engine.zn` | Workers, frame cache, export | render, sound, squeeze, shelf |
| `icons.zn`, `kit.zn` | Look, controls, menus, windows | RVE |
| `past.zn` | Many versions of a text in little memory, for undo | shared |
| `session.zn` | What is open and selected, commands, undo | model, engine, past |
| `toolbar.zn`, `project.zn`, `controls.zn`, `library.zn`, `viewer.zn`, `timeline.zn`, `timeline_marks.zn`, `graph.zn`, `dialogs.zn` | Panels | kit, session |
| `cards.zn` | The moving pictures on the start screen | kit, shared |
| `demo.zn`, `demo_kit.zn`, `demo_*.zn` | The three examples and the short words they are written in | session |
| `hunt.zn`, `viewer_track.zn` | Tracking in the editor: starting it, the boxes in the viewer | track, session |
| `wire.zn` | Lines of text over pipes and sockets | shared |
| `hands.zn`, `glance.zn`, `tools.zn` | What an assistant can do, one frame as PNG, and the list of the tools | session, export, track, json |
| `guest.zn`, `mcp.zn` | Assistants in the open window, and `galva mcp` | hands, wire |
| `main.zn` | Window, layout, shortcuts, command line | all |

No module may use one below it in this list. Everything from `engine.zn` up
works without a window.

## Conventions

- **Time** is a float. Keyframes are in the layer's own frames (`model.to_layer`,
  `model.to_comp`). Functions here take the composition's time in frames unless
  they say *layer time*.
- **Markers** are one list in `model.zn`, in the order of time. A marker belongs to a composition or to a
  layer; for a layer its time and length are in the layer's own frames, so it moves and stretches with it.
- **Layer space** is in pixels of the layer. Its origin is the top left corner
  for solids, images, video, compositions and adjustment layers, and the middle
  for shapes, text and nulls (`model.centered`). Position is in the pixels of
  the composition; for a child it is in the space of its parent. x goes right,
  y down, z away from the viewer. Angles are degrees, clockwise.
- **Scale `s`** is output pixels for one layer unit. Everything measured in
  pixels (blur, stroke, offsets) is multiplied by it, so a half size preview
  looks like the full frame.
- **Pictures** are `pix` slots. Whoever takes one drops it, or hands it on.
- **Evaluated values** come from `value.at p, layer_time`, never from
  `model.sample`, so expressions work everywhere.
- **Same input, same output.** A frame depends only on the project and its
  time. Random numbers are made from slots, seeds and time, never from a clock
  or from what was drawn before.

## Interfaces

### value.zn

```
at [int p, float t] int           layer time; result in value.r0 .. r3, words, path_slot
num [int p, float t] float        the first number
of [int layer, int part, str key, float t] float    find and evaluate, 0 when missing
error_of [int p] str              why the expression of p failed, or ''
check [int p, str text] str       '' when this text is a valid expression for p
signature [int comp, float t] int hash of everything that affects the frame, in sig0, sig1
```

A failed expression gives the keyframed value. `path_slot` is a `model.paths` slot
that is valid until the next call. Evaluating may recurse into other layers;
circles end with the keyframed value and an error.

### space.zn

A matrix is nine numbers, row by row, and takes (x, y, 1) in layer space to
(X, Y, W) in the pixels of the composition; divide by W.

```
layer_matrix [int l, float t] bool     fills space.mat; false when it can not be seen
inverse [] bool                        space.mat to space.inv
map [float x, float y] int             through mat: space.px, py, pw
unmap [float x, float y] int           through inv
depth [int l, float t] float           distance from the camera, for sorting
parent_matrix [int l, float t] bool    the space its position is in
opacity [int l, float t] float         0 to 1
visible [int l, float t] bool          in its time range, switched on, solo rules
```

### vector.zn and type.zn

`region` is the part that is needed, in output pixels of layer space times s;
nothing outside has to be drawn. A picture may be smaller, never has to be
larger. Boxes are in layer units and unscaled.

```
vector.image [int l, float t, float s, int x0, int y0, int x1, int y1] int    pix slot or -1 when empty
vector.box [int l, float t] bool               bx0, by0, bx1, by1
vector.outline [int l, int part, float t] int  the path of a shape before modifiers, a path slot
vector.mask [int part, float t, float s, int x0, int y0, int x1, int y1] ptr int    coverage 0 to 8192 a pixel
type.image / type.box                          the same for text
type.caret ...                                 for editing text in the viewer
```

`t` is layer time here.

A style is a part in the space `in_style`: letters from one to another, and what is different about them.
`gather` in `type.zn` cuts the text where a style begins or ends into pieces (`Mix`), and lets the styles work
on them in their order. Pango lays the pieces out, and its fonts already have the size of their piece, so
outlines come in ems of the text. When the text changes, `arrange.move_styles` keeps styles with their letters.

### lamps.zn and pile.zn

```
lamps.gather [int c, float t] int              the lights that are on
lamps.begin [int l, float t] bool              the material of a layer; false when light does nothing to it
lamps.plane [int l, float t, float s] bool     where its pixels lie, after space.layer_matrix
lamps.shadow_of [int cast, int l, float t, int share] int    this shape throws a shadow on it
lamps.shine [int img, int l, float t] int      lights the finished picture, in place
lamps.find_cast / keep_cast / forget           shapes that throw shadows, by layer and signature
pile.begin, add, sort                          pieces from the back to the front, in pile.sorted
```

Drawing a layer may draw others, and that replaces the lights in `lamps`. So
`render.zn` draws every shape that throws a shadow first, and calls `gather` and
`begin` again before `shine`. A nested composition has lights of its own.

### fx.zn

```
run [int img, int part, int l, float t, float s] int
```

Takes the picture, returns the slot of the result: the same one changed in
place, or another after dropping the first. A result may be larger. `t` is
layer time. Points are in layer units. An effect with a layer parameter finds
that layer's picture, already in this layer's space, in `fx.input` (-1 when
none). `fx.bleed part, t, s` says how far outside its result an effect looks or
spreads, so cropping stays correct. Echo and posterize time are done by
`render.zn`, because they need other times.

### media.zn

```
probe [str path] bool                 kind, w, h, fps, frames, sound, problem
image [int asset] int                 a pix slot kept in a cache; do not drop it
image_for [int asset, float s] int    the same, halved as often as this scale allows
video [int asset, int frame, float s] int    the same
samples [int asset] ptr int           stereo at 48 kHz, 16 bits a side in one int
peaks [int asset] ptr int             the loudest value of every 1/100 s, 0 to 1000
```

### render.zn

```
frame [int comp, float t, int div, ptr int out, int x0, int y0, int x1, int y1] bool
```

Writes 0xAARRGGBB rows of the width `size_w comp, div`, only inside the
rectangle. `div` is 1, 2, 3 or 4: full, half, third, quarter. With
`render.keep_alpha` the background stays transparent and colour is straight.

### engine.zn

```
start [int workers, int megabytes] bool   before the window opens
sync [] int                               after changes: publish the project
view [int comp, int div, float playhead, bool playing] int    what matters now
pump [] bool                              every tick; true when something arrived
frame [int comp, int f, int div] ptr int  a finished frame or null; frame_w, frame_h
nearest [int comp, int f, int div] ptr int   the same, else the best stand-in
cached [int comp, int f, int div] bool    for the green line
export [...]                              see the file
```

### Memory

The rules that keep it small. `tests/engine.zn`, `tests/render.zn`, `tests/squeeze.zn` and
`tests/media.zn` check them.

- **One shelf.** A worker that finished the picture of a layer that others may need (it does
  not change from frame to frame) puts it on the shelf in shared memory, and every worker
  lends it from there. The key has all that can change a pixel: layer, signature, the exact
  scale, the rectangle. What was not asked for again within ten frames goes first. It may
  take a sixteenth of the computer's memory, between 96 and 768 MB (`render.shelf_size`).
- **Packed frames.** `squeeze.zn` packs a finished frame to 6 to 40 % of its size without
  losing a bit, and opens it again in one to four milliseconds. The preview may use what the
  settings say (512 MB), and gives back what it does not need.
- **Exact buffers.** `pix.take` reuses an old buffer only when it is at most twice too
  large, and keeps no more than `pix.idle_most` spare pixels.
- **Files in the size they are seen in.** `media.image_for asset, s` opens a halved copy
  of a photo (`image-1`, `image-2`, ... next to the frames in the cache folder) when it is
  shown at less than 40 % of its size.
- **Rest.** A worker with nothing to do for 1.5 seconds lets go of what it keeps, after a
  minute the shelf is emptied too. It then needs about ten megabytes.
- **Another project.** `session.work` counts the projects that were opened. Compositions have
  the same numbers in each, so whoever remembers something by number looks at it.

None of this may change a picture: a frame that came from the shelf is the same, to the bit,
as one that was drawn alone.

### finder.zn, track.zn and latch.zn

```
finder.begin [...] int, follow [...]      a spot of one view found again in the next; found_x, found_y, alike
track.start [int l, int at_frame, int way, int frames, bool only_picked] bool
track.pump [] int                         0 nothing new, 1 new keyframes, 2 it has ended
latch.attach, steady, pin                 keyframes for another layer, or for the same one
```

A track point is an effect that leaves the picture alone, so it is saved, copied
and animated like any other. The search starts where the spot was and where it
was going, then a fit of place, turn, size and brightness gets it to a small part
of a pixel. The spot it compares with stays the first one until it looks too
different, so errors do not add up.

### calm.zn

```
calm.start [int l] bool                   measures all frames of a video or composition
calm.pump [] int                          0 nothing new, 1 progress, 2 it has ended
latch.calm [...]                          keyframes that take the shaking back
```

Every step from one frame to the next stands alone, so three processes share them.
Corners are picked in tiles all over the picture and followed there and back; pairs
of them propose a movement, and the one that most agree with wins. Someone walking
through is outvoted unless they fill most of the picture.

### How large a picture may get

Effects look beyond what is seen, and compositions in compositions add that up.
`render.zn` allows one picture at most five times the pixels of the frame (never
less than three million) for that; `fx_base.spread` keeps to the same limit.

### lottie.zn

```
lottie.load [str file] int        a new composition, or -1 with `problem`
lottie.is_name [str file] bool    does the name end in .json, .lottie, .aep or .aepx?
lottie.left_out                   what the file has and Galva has not, for a message
```

A Lottie file is what After Effects had, so most of it has a place here with the same name and the same
numbers. What needs work:

- Groups in groups become parts one after the other. Each part gets the places of all its groups in one
  matrix. Where several of those move, the result is worked out for every frame and written as keyframes.
- One easing for each axis is written frame by frame too when the axes differ.
- A paint fills all outlines before it in its group at once, so that opposite directions leave a hole.
  That is what `Together` in *Combine* means.
- A path that is cut twice gets one trim that says the same, frame by frame when something moves.
- Expressions come wrapped: `var $bm_rt;`, `sum()` for +, and the result in `$bm_rt`. Where that is only
  the wrapping it is taken off, otherwise `expr.zn` knows it (`Program.exported`). One that does not run
  here is switched off and reported. That is mostly those of rigs that count their way through groups.
- `json` holds one file at a time. Whatever was parsed before `load` is gone after it.

`tests/lottie/features.json` has a small animation for every feature, and `features.txt` the colors that
lottie-web, the usual player, shows for it.

### aepx.zn

```
aepx.is_xml [bytes file, int n] bool
aepx.turn [bytes file, int n] bytes   the same project as an `.aep`, `aepx.length` bytes long
```

An `.aepx` is the same tree with a tag for each chunk. It is turned into the bytes of an `.aep` first, so there
is only one reader.

### aep.zn

```
aep.read [bytes file, int n] str   the project as JSON, or nothing with `problem`
```

An After Effects project is a tree of chunks: four letters, a length, and what is in it, numbers with the
large end first. Nobody has published what the chunks say. What stands in `aep.zn` was found out by comparing
projects with the Lottie files that were exported from them. Every read is checked against the size of the
file, because damaged projects happen.

It writes the Lottie form with a few members more, which `lottie.zn` understands when `native` is set:

- Keyframes carry speeds and influences (`os`, `oi`, `is`, `ii`) as After Effects keeps them, and `join`
  makes the easing out of them.
- `x` is an expression. One that does not run here is switched off and reported.
- `like` are the effects that have one like it here. `effect_like` is the table by number of the setting,
  `effect_named` the one by its name: `Wave_Height/n=height` takes the setting *Wave Height*, and the letter says
  what is done to it. Names only fit projects made in English. In others the effect comes with its usual
  settings, and that is reported. An effect that is in no table is reported by its name.
- Places in effects are parts of what the effect works on. For texts and shapes that is the whole composition,
  so `find_area` looks up where it lies around the layer.
- `own` are settings of cameras, lights and materials, `lost` is what has no place here.

A layer that runs backwards is written as if it ran forwards, with the flag `back`, and turned around with
`model.mirror_layer`. Time never runs backwards inside Galva: *Play backwards* mirrors the keyframes too.

Markers are keyframes without a value (`mrst`), with their words in a list beside them (`Nmrd`). Those of a
composition lie on a layer of their own, in `SecL`.

The composition that no other one shows and that has the most in it opens first.

A shape, text or picture that is an adjustment layer there becomes two layers: an adjustment, and what it
was, hidden, as its matte (`lay_over` in `lottie.zn`).

Seen in real projects and compared: shapes, solids, texts, masks, mattes, parents, stretched time, nested
compositions, easing. How runs of a text are counted was seen too, but no text with two looks was at hand. Written from the names alone, because no project with them was at hand: most effects,
layer styles, cameras, lights, text animators, text on a path, tapered strokes, separated positions, time remapping, most blend modes.

`tests/aep.zn` makes a small project itself, chunk by chunk, and is the shortest way to see how one is built.

### Assistants

`mcp.zn` speaks the protocol and nothing else. A call goes to `hands.call`, in
this process or, through a socket in `$XDG_RUNTIME_DIR/galva`, in the window
(`guest.zn`). What takes time says so, and `hands.ready` is asked until it is
done; the window goes on drawing meanwhile. A call that fails takes back what it
did, one that works is one step to undo. A new tool needs a function in
`hands.zn`, its name in `carry_out`, and its description in `tools.zn`.

Looking at one letter of a `str` measures all of it. Pictures travel as text of
some megabytes, so `json.zn` copies into `bytes` first.

## Look

The rules and numbers are in `docs/LOOK.md`.
Space separates things, not lines. Fills only where something can be pressed or
typed in. One accent means on, selected or yours, and is never the colour of
words. Icons are drawn for Galva: round, thick, two tones.

## Zinc notes

- `f a add b` is `[f a] add b`. Bracket every argument that is not a single
  word: `f [a add b], [g c]`. Bracket conditions that mix `and`/`or`.
- No `else if`: write `else [ if [...] [...] ]`. No hex numbers. No negative
  literals: `0 sub 1`, `0.0 sub 2.5`.
- `'[name]'` puts a plain variable into a string and only works in `io.print`
  safely; elsewhere join with `str.concat` and free the pieces.
- `x as int` cuts towards zero, also for negative numbers. Use `floor` first.
- `float` is a C double, `int` 32 bits, `char` 4 bytes: use `bytes` for bytes.
  `long` exists only in `extern fn`. Integer overflow wraps.
- `a[i].b[j] = x` works through pointers and across modules, `ptr add i` does
  not. An array needs its full list of starting values, so keep larger tables
  in `sys.alloc` memory.
- No function pointers and no threads. Processes and shared memory do the
  parallel work (`engine.zn`).
- A `pub` global is known by its bare name in every module, and there it hides
  an alias or a function with the same name: `pub int m` breaks `m.props`
  everywhere. Give public globals names nobody uses for those.
- A row that shows buttons only under the mouse asks `kit.near`, not `kit.over`. Nothing is `over` while a
  button is held, so the pressed one would be gone before it is let go.
- `pix.drop` may free the buffer at once. How much is kept for later frames is said under
  *Memory*.
- `clock []` counts processor time in microseconds. Build with
  `-O3 --native`; the pixel loops are written so LLVM can use wide registers:
  plain `while` loops, local `ptr int` copies of the buffers, no calls inside.
