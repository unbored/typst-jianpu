# Jianpu

English | [简体中文](README.md)

Jianpu is a work-in-progress package for typesetting numbered musical notation in Typst. It supports automatic system breaking at bar lines, duration lines, octave dots, chords, grace notes, tuplets, slurs, ties, repeats, lyrics, annotations, and inline notation.

![Jianpu showcase](showcase.png)

## Font Requirements

Numerals use Arial by default. Accidentals and attached music symbols use Bravura Text. These fonts are not bundled with the package, so they must be installed or supplied through Typst's `--font-path` option. The numeral font can be changed with the `font` parameter.

## Quick Start

```typst
#import "@preview/jianpu:0.1.0": jianpu, jianpu-inline, jianpu-title

#jianpu(```melody
1 2 3 4 | 5/ 6/ 7/ 1/ |
```)
```

Use raw blocks to attach lyrics to the preceding melody:

```typst
#jianpu(
  ```melody
  1 2 3 4 | 5 6 7 1 |
  ```,
  ```lyrics
  Twin-kle twin-kle lit-tle star |
  ```,
)
```

Inline notation inherits the surrounding text size:

```typst
Text before #jianpu-inline("1 2/ 3//. 4'") text after.
```

## Rich Annotations

Rich note annotations `^[...]` and `_[...]` can call external renderers through `annotation-scope`, for example `annotation-scope: (jianzi: single-jianzi)` with `1^[#jianzi("散勾一")]`. Here `single-jianzi` is the renderer returned by the external package's `init()`. The same parameter works with `jianpu-inline`. Only explicitly supplied names and Typst's standard scope are available; quoted plain-text annotations remain literal. Inserted content uses the usual annotation sizing and collision avoidance without consuming a track slot.

## Custom Tracks

Register an external raw language with `tracks`. The score renderer has no dependency on the extension package:

```typst
#let qin-score = jianpu.with(tracks: (jianzi: init-track()))
```

Here `init-track` comes from the separate jianzi package. Attached tracks follow the preceding melody's main-note slots and line breaks. Chords consume one slot; grace notes, extension dashes, and tied continuation notes consume none. This applies to lyrics and all custom tracks, including tie chains across bars and systems. Do not insert `_` for tied continuations. Slurs do not change slot counting.

A descriptor provides `parse(source)`, returning an array with `none` for skipped slots, and `render-item(data)`, returning `(body: content, anchor-x: length)` in a Typst context. The body is a fully laid-out box, and the anchor is measured from its left edge before scaling. Optional `height` (default `1em`) and `gap` (default `0.2em`) are resolved against the score size. The jianzi adapter defaults to `2em` height.

The jianzi syntax uses whitespace to separate note slots, `_` to skip a slot, and ASCII commas to join horizontal members. `g1[...]` selects a zero-based alignment reference. Annotation boxes such as `a[琴九]` use longest matching glyph names and aliases, with a single-character fallback; parenthesized formulas stay intact. Inside `a[]`, commas first divide columns, then up to four units stack vertically within each column; spaces are forbidden. Prefer `a[下九,吟]` for one note slot and `a{琴九 六,七}` for an annotation scope across multiple slots. Content may extend beyond the score edges, but adjacent visible items retain their minimum gap.

Single quotes preserve a natural-input combination as one annotation unit: `a[上'游吟'九]` stacks three units. Quotes cannot nest; explicit formulas still use parentheses.

## Basic Syntax

- `1` to `7` represent pitched notes; `0` and `X` are also treated as notes.
- `/`, `//`, and `///` add one, two, or three duration lines.
- `'` and `,` add upper and lower octave dots.
- `.` adds an augmentation dot.
- `#1`, `b2`, and `n3` add sharp, flat, and natural accidentals.
- `c[1 3 5]` or `chord[1 3 5]` creates a chord.
- `g[6 7] 1` or `grace[6 7] 1` creates grace notes before the main note.
- `t3[1 2 3]/` or `tuplet3[1 2 3]/` creates a tuplet.
- `1( 2 3 4)` creates a slur; `1~ 1` creates a tie.
- `1 tempo[4=96]` places a metronome mark above the preceding note. Use `tempo[8=120]` for eighth-note beats or `tempo[4.=72]` for dotted quarter-note beats. Supported denominators are 1, 2, 4, 8, 16, 32, and 64. Spaces around `=` are allowed. The mark uses Bravura Text music glyphs, stays indivisible, and does not change duration or attached-track slots.
- `r{ ... }` or `repeat{ ... }` creates a repeated section.
- `|` draws a bar line and is the only automatic line-breaking opportunity.

See the [Chinese README](README.md) for the complete notation reference and current limitations.

## Title

Optional `left` and `right` accept strings or Typst content. They appear below the key/meter and authors respectively, inherit the surrounding text style, and can be used without the existing metadata fields.

```typst
#jianpu-title(
  [Song Title],
  subtitle: [Subtitle],
  key: "1=G",
  meter: "4/4",
  authors: (
    (name: [Author], role: [Lyrics]),
    (name: [Composer], role: [Music]),
  ),
)
```

## Development

Repository examples use relative imports so they compile directly against the working tree:

```console
typst compile --root . tests/visual.typ tests/visual.pdf
typst compile --root . examples/showcase.typ showcase.png
```

The package is licensed under the Apache License 2.0.
