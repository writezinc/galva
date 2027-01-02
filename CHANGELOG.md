# Changelog

What is new in Galva, newest first. The numbers mark milestones on the way to 1.0. Those before 0.14.0 were
given afterwards and have no downloads.

## 0.14.0: Text styles

**New**
- Text styles: letters of one text can have their own font, weight, size, color, stroke, tracking, line height and
  baseline. Select letters in the picture and press *Style selected letters*. Styles stay with their letters when the
  text changes, and everything in them can be animated
- Bevel has four styles: Inside, Outside, Emboss and Pillow
- Tapers of strokes in pixels, and waves by their number
- Assistants can style words with `add_part` and the type `style`

**Better**
- Undo needs far less memory: a step only keeps what is different, not the whole project
- Project files with many keyframes are up to 16 % smaller. Older versions can still open them

**After Effects import**
- Texts with more than one look come in with styles, raised and lowered letters too
- All bevels but the one of a stroke, tapers in pixels, and waves in cycles

**Fixed**
- With FFmpeg 7.1, as in Debian 13, video showed the wrong frames

## 0.13.0: More from After Effects

**New**
- Effect Gradient overlay: up to five colors, straight, round, around, mirrored or as a diamond. It fits itself to
  what the layer shows
- Orientation for 3D layers: which way they face before the rotations turn them

**After Effects import**
- `.aepx`, the XML form of a project
- 44 more effects: Transform, Levels, Hue/Saturation, Color Balance, Black & White, Channel Mixer, Fractal Noise,
  Turbulent Displace, Wave Warp, Motion Tile, Mosaic, Roughen Edges, Displacement Map, Set Matte, Keylight and others.
  Their settings are found by their English names
- The layer style Gradient overlay, and layers in 3D whose orientation moves

**Fixed**
- Places in effects, like the start of a gradient, came in at the wrong spot
- 3D layers from Lottie files lost their orientation

## 0.12.0: Curves and styles

**New**
- Text follows any path you draw as a mask: with margins, reversed, upright, or spread from end to end.
  *Put text on a path* makes an arc to begin with, and you can type and select on the curve
- Strokes of shapes can grow, thin out and wave
- Effects: Inner glow and Satin

**After Effects import**
- Text on a path, tapered and wavy strokes, and the layer styles Bevel, Inner glow and Satin
- Shapes, texts and pictures that are adjustment layers

**Fixed**
- A damaged project could crash Galva

## 0.11.0: Lottie expressions

**New**
- *Play backwards* works for every kind of layer
- Text can have only an outline
- Expressions know nested functions and `switch`

**Import**
- Expressions in Lottie files are kept and run. In 44 real files, 482 of 600 work. The others are switched off
  and you are told
- After Effects layers that run backwards, text ranges counted in letters, words or lines, and wiggly selectors
- Paths that are trimmed twice

## 0.10.0: Markers

**New**
- Markers on the ruler and on layers, with words, a length and a color
- Shift+8 adds one, also while playing. They can be dragged, stretched and edited, and everything snaps to them
- J and K stop at markers too
- Expressions read them with `thisComp.marker` and `thisLayer.marker`
- They come in from After Effects and Lottie files, and assistants can see and set them

## 0.9.0: After Effects import

**New**
- `.aep` files open and import: compositions, layers, keyframes with their easing, parents, masks, mattes, texts,
  shapes, expressions, cameras, lights, and effects that have one like it here
- What has no place in Galva is named in a message

**Fixed**
- Lottie keyframes that missed a frame by rounding
- The project panel could still show a picture of the project before

## 0.8.0: Lottie import

**New**
- `.json` and `.lottie` animations become compositions with real layers, shapes, keyframes, masks, mattes, texts
  and effects. They can be imported, dropped on the window, or rendered from the command line
- Shapes: gradients with up to five colors, gradients on strokes, skew, and open overlaps

**Faster**
- Lights and shadows up to twice as fast, radial blur and light rays twice as fast

**Fixed**
- Animated paths and masks no longer vanish between keyframes

## 0.7.0: Calm and light

**New**
- A quieter timeline: gray bars, with color only where something moves, and sound waves in the bars
- A new palette for labels
- Three new examples, shown on the start screen as pictures that play under the mouse
- Text along a circle

**Lighter**
- With every preview frame ready, the examples and a Full HD video project took 120 to 420 MB in our tests.
  An empty window takes about 30 MB

**Fixed**
- After opening another project, frames and the zoom of the one before could stay

## 0.6.0: Claude, and every button

**New**
- `galva mcp` lets Claude and other assistants build, animate, track, look at frames and export: 26 tools. They
  work in the open window, where every call is a step you can undo, or without a window
- *Steady the shot* takes the shaking out of a video without any points
- The right button opens a menu on the picture too

**Fixed**
- Buttons that only show under the mouse did nothing: *More* on effects, the expression button, the plus in the
  library, *Reset* in the timeline, and closing other tabs
- Undo stays in the composition where the change was made
- Huge blurs and far corner pins could stop the render

## 0.5.0: Motion tracking

**New**
- Track points follow a spot through a video, to a small part of a pixel
- What they find can move another layer, hold a shaky picture still, or pin a layer between four corners

## 0.4.0: Lights and shadows

**New**
- Point, spot, parallel and ambient lights with falloff and soft shadows, placed and aimed in the viewer
- A material for every 3D layer: how it takes light, throws and gets shadows, shines and lets light through
- 3D layers that pass through each other

## 0.3.0: Finer work

**New**
- Rulers, and guides that are saved with the project
- Text boxes, drawn with the text tool
- Handles for the expansion and feather of a mask
- Alt and a click on a stopwatch writes an expression
- Effects turn and grow with their adjustment layer

**Better**
- A layer stays where it is when it gets or loses a parent
- Finished pictures of layers are kept, so frames come faster

## 0.2.0: The editor opens

The first version with a window. All of it came together here.

**Layers**
- Text, shapes, video, pictures, sound, solids, nulls, adjustment layers, cameras and other compositions
- Parents, track mattes (alpha and luma, also inverted), masks with six modes, 34 blend modes and motion blur
- Trim, split, stretch, freeze and remap time. Labels, solo, lock, shy and guide layers
- Align, spread evenly, fit, center and flip

**Animation**
- Keyframes with a graph editor for values and speed, motion paths, and separate X and Y
- 15 easings, among them Snappy, Back, Bounce and Spring
- Expressions such as `wiggle(2, 30)` and `loopOut()`, with errors in plain words
- 49 ready animations: Pop in, Typewriter, Draw on, Decoder, Shake, Heartbeat and more

**Text and shapes**
- Animators by letter, word or line: position, scale, rotation, skew, opacity, tracking, blur and color
- Rectangles, ellipses, stars, polygons, and paths with the pen
- Combine, trim, repeat, round, offset, twist, pucker, zigzag and wiggle. Fills, gradients, strokes and dashes

**3D**
- Cameras with depth of field, and layers that turn in space

**88 effects**
- *Blur and sharpen:* Gaussian blur, Box blur, Directional blur, Radial blur, Lens blur, Sharpen, Unsharp mask
- *Color:* Brightness and contrast, Levels, Curves, Hue and saturation, Exposure, Vibrance, Color balance,
  Temperature and tint, Tint, Tritone, Gradient map, Black and white, Invert, Posterize, Threshold, Change color,
  Channel mixer, Look
- *Light:* Glow, Drop shadow, Inner shadow, Outer glow, Outline, Bevel, Long shadow, Light sweep, Light rays,
  Vignette, Lens flare
- *Generate:* Fill, Gradient ramp, 4-color gradient, Fractal noise, Checkerboard, Grid, Stripes, Circle, Scanlines,
  Particles, Confetti, Starfield
- *Distort:* Transform, Corner pin, Displacement map, Turbulent displace, Wave warp, Ripple, Twirl, Bulge, Sphere,
  Polar coordinates, Mirror, Offset, Motion tile, Kaleidoscope, Lens distortion, Glitch, Chromatic aberration,
  Magnify
- *Stylize:* Mosaic, Halftone, Find edges, Emboss, Roughen edges, Film grain, Pixel art, VHS, Cartoon
- *Keying and matte:* Chroma key, Luma key, Simple choker, Feather edges, Set matte
- *Transition:* Linear wipe, Radial wipe, Iris, Venetian blinds, Block dissolve, Gradient wipe
- *Time:* Echo, Posterize time
- And sliders, angles, colors, points, checkboxes and layers as controls for expressions

**Editor**
- Laid out like After Effects, with many of its shortcuts, and tabs for compositions
- Ctrl+Space finds any command
- Dark and light, and an interface that can be made larger
- Snapping, a work area, looped playback, and previews at full, half or quarter size
- Unsaved work is kept safe every ten seconds and offered after a crash

**Export**
- MP4, WebM, ProRes, GIF, PNG pictures and WAV, a single frame, and all of it from the command line

## 0.1.0: Groundwork

- The project format, undo and redo, the clipboard, and the commands for layers
- The first pieces of the renderer, media, and RVE's stage, which draws the interface
