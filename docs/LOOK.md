# How Galva looks

The numbers live in `src/theme.zn`, the controls in `src/kit.zn`, the icons in
`src/icons.zn`. `tests/kit_gallery.zn` shows all of them in one window.

## Rules

- The picture is the brightest thing. The interface is gray and quiet around it.
- No borders and no separator lines. Space and soft fills keep things apart.
- The accent lies only behind things: what is on, what is selected, the playhead.
  Words are never in the accent.
- One main button in a place. It is the text colour turned around, not the accent.
- Corners grow with the thing: a small button is a little round, a dialog a lot.
- Only things that lie above others have a shadow: menus, popovers, dialogs, messages.
- Things move only as an answer to the hand, and for less than a quarter of a second.
  `kit.still` turns all movement off.
- Words are short, plain, and in sentence case. A label has no colon.
  An error says what to do next.
- Every icon button has a tooltip with its shortcut.

## Colours

| Name | Dark | Light | For |
|---|---|---|---|
| bg | #0E0E0E | #FFFFFF | the window, behind the picture |
| s1 | #181818 | #F6F6F6 | panels and dialogs |
| s2 | #232323 | #EDEDED | fields, soft buttons, menus |
| s3 | #2E2E2E | #E2E2E2 | the same with the mouse on it |
| tx | #EDEDED | #171717 | words, and the ground of the main button |
| mu | #9B9B9B | #676767 | labels, second icons |
| faint | #5C5C5C | #A8A8A8 | off, hints |
| ac | #2E66FF | #2E66FF | on, selected, playhead |
| picked | #1C2C57 | #D6E2FF | a selected row |
| bad | #FF8080 | #C62828 | error words |
| bad_fill | #C93A3A | #C62828 | a button that destroys something |
| warn | #F2B84B | #A96500 | look out |
| good | #3FBF6A | #1E8A45 | done, kept frames |
| bar | #303030 | #E3E3E3 | a layer in the timeline where nothing moves |
| ring | #3B94F7 | #3B94F7 | around what has the keyboard |

White on the accent has a contrast of 4.7. `faint` is only for things that are off
and for hints; whatever has to be read is `tx` or `mu`.

## The timeline

A layer is a quiet gray bar. Its label is a thin mark at the front, and the label's
colour fills the bar only where a value really changes, from keyframe to keyframe. So
the coloured pieces are the movement of a project, readable from across the room, and
an untouched layer stays calm. A selected layer is coloured from end to end. Sound shows
its wave in the bar. A faint line beyond the ends is what is left of the file.

The twelve labels (`theme.label`) have the same lightness and strength, so none shouts;
`theme.label_deep` is the darker one of the pair for a large area. New layers get theirs
from their kind (`model.kind_tint`): text amber, shapes green, solids coral, images
pink, video aqua, compositions sky, sound lime, lights orange, cameras slate, the rest
gray.

## Examples

`src/demo_*.zn` draw them, `tests/demo.zn` watches over them. Each is one idea, drawn
the way a designer would: few colours that belong to it, one or two loud typefaces, real
things instead of floating shapes. No glows, no gradients behind words, no particles, no
captions that say what is seen anyway. `assets/examples.jpg` holds twelve frames of each
for the start screen; make it again when an example changes.

## Sizes

In logical pixels. The stage scales them for the screen.

| What | Size |
|---|---|
| Control in a panel | 28 high |
| Control in a dialog or toolbar | 34 and 32 high |
| List row | 28 high |
| Padding of a panel | 12 |
| Space between controls | 6 to 8 |
| Space between panels | 6 |
| Text | 13, labels in 400, buttons in 500 |
| Small text, units, shortcuts | 12 |
| Title of a dialog | 15 in 600 |
| Icon | 16, in toolbars 18 to 20 |
| Corners | about a quarter of the height for controls, panel and menu 12, popover 14, dialog 18 |
| Inside corner | outside corner less the gap between them |

The font is Inter. Dimmed ground behind a dialog: half black.

## Movement

| What | Time |
|---|---|
| Menu or popover comes | 130 ms |
| Dialog comes, rising 10 px | 200 ms |
| Mouse on a control | 160 ms or less |
| Message | 180 ms in, stays 3.2 s; with a button 6.5 s; an error 9 s |

## Behaviour

- A number is dragged sideways: Shift is ten times faster, Ctrl ten times finer.
  A click opens it for typing, and sums like `12*3` work.
- Enter hands in, Escape takes back, Tab goes on.
- Escape closes the topmost thing only. A press beside a menu only closes it.
- `kit.settled` is the moment for an undo step, `kit.changed` is every frame of a drag.

## Icons

161 icons on a 24 grid, solid and rounded. Two tones: the main shape in full, a
second part lighter, so they stay readable at 16. `icons.named` finds one by name.

## The mark

A bold round G whose bar ends in a keyframe. `icons.mark` is the one-colour mark for
the interface; it is readable from 16 px. `assets/galva.svg` and `assets/galva.png`
are the app icon: the mark in white on a rounded square in the accent. Leave a
quarter of its width free around it, and do not put it on a busy picture.
