# Chess Board <!-- omit from toc -->

**Contents**

- [Features](#features)
- [Printing](#printing)
- [Parameters](#parameters)

A parametric 8x8 chess board, printed as four 4x4-field quadrants (2x2) that are joined with round fluted dowels. The default board is 260 mm square, each quadrant 130 mm, so it fits onto a 256 mm printer bed.

> 🔗 [Chess Board on MakerWorld](https://makerworld.com/en/makerlab/parametricModelMaker?from=model_page&modelName=chess-board.scad&scadUrl=https%3A%2F%2Fraw.githubusercontent.com%2Fjhermann%2Fthings%2Frefs%2Fheads%2Fmain%2Fmodels%2Fchess-board%2Fchess-board.scad)

> ![model view](model-image.png)

> ![exploded view](exploded-view.png)

## Features

- **Dowel joints:** every seam half carries horizontal dowel holes, by default two per half seam, eight dowels in total. The fluted round dowel has six ribs that squeeze into the hole for a snug, glueable fit.
- **Teardrop holes:** the quadrants are printed flat, so the horizontal dowel holes are teardrop shaped, with the tip pointing up. This prints without supports.
- **Hidden seams:** a small triangular (90° V) groove runs along every field edge and around the 8x8 field area. The seams between the quadrants run exactly along the grooves of the centre lines, where they are barely visible.
- **Two colours:** the light fields and border rise by `field_relief` (default 0.4 mm) above the dark base. With `with_ams` enabled (the default), the dark fields rise to the same height. Disable it for a raised light surface that can be printed with a single filament change.
- **Chamfered perimeter:** the outer top and bottom edges have an adjustable 45° chamfer. The bottom chamfer helps reduce elephant's foot; both are disabled by setting `outer_chamfer` to 0.

## Printing

The parts are laid out flat on the plate, top face up:

| Plate | Content                       |
| ----- | ----------------------------- |
| 1-4   | One quadrant each             |
| 5     | All dowels, standing upright  |

For AMS printing, use the 3MF generated on MakerWorld, or assign or paint the field colours in the slicer; an STL does not retain the preview colours. Without AMS, set `with_ams` to false and change from dark to light filament at `board_thickness - field_relief`. A positive `field_relief` is needed for this colour change.

Slide a dowel halfway into the holes of one quadrant, then press the neighbouring quadrant onto it. Add a drop of glue for a permanent joint.

## Parameters

| Parameter              | Meaning                                                  |
| ---------------------- | -------------------------------------------------------- |
| `field_size`           | Edge length of a field                                   |
| `board_thickness`      | Thickness at the border and the light fields             |
| `border_width`         | Plain frame around the 8x8 fields                        |
| `field_relief`         | Height of the field layer above the dark base (0 disables it) |
| `with_ams`             | Also raise dark fields to the light-field height (default true) |
| `outer_chamfer`        | Width of the 45° chamfers on the outer top and bottom edges (0 disables them) |
| `groove_width`         | Width of the V-groove; its depth is half of it           |
| `dowel_diameter`       | Diameter across the dowel's ribs                         |
| `dowel_length`         | Total dowel length, half of it goes into each quadrant   |
| `dowel_flutes`, `dowel_flute_depth`, `dowel_flute_width` | Shape of the dowel's flutes |
| `dowels_per_half_seam` | Dowels along each half of a seam                         |
| `dowel_tolerance`      | Radial clearance of the dowel in its hole                |

The board must be thick enough to hold the dowel hole plus a wall below and above it; the default thickness of 12 mm suits the default 6 mm dowel.

The dowel is the fluted dowel from `parts/joining/dowel.scad`.
