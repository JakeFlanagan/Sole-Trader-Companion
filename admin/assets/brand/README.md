# Brand assets

`stc-mark.svg` is the source of truth. Everything else is derived from it.

A balance scale, because the app weighs what a thing cost against what it
sold for. Drawn on a 48-unit grid.

Deliberately an antique balance rather than a modern one. The beam is an
ogee - flat through the middle, sweeping down to the tips - instead of a
straight bar, and the pans hang on chains that splay to the pan rim rather
than sitting on rigid posts. Both are what stop it reading as a generic
"justice" glyph.

The competing constraint is the 16px favicon, which is why the structure
is a 2.8-unit stroke (about 6% of the width) and the chains a 1.5. Thinner
chains looked better at 512px and disappeared at 32. There is no lettering
inside the mark for the same reason - at favicon size three letters under a
glyph turn to mush, and the app bar already says the name beside it.

Beam tips sit directly above the pan centres. They did not at first, and
the chain triangles came out visibly lopsided.

- `stc-mark.svg` - the mark alone, painted with `currentColor` so it takes
  the surrounding text colour. This is what the app bar renders.
- `stc-lockup.svg` - mark above an `STC` wordmark, also `currentColor`.
  For anywhere the mark has to stand on its own without the app's own
  chrome naming it, the marketing site being the obvious one.

The wordmark is real vector paths, not `<text>`. A logo that renders
differently depending on whether a font resolved is not a logo.
Outlines were taken from the bundled `fonts/Roboto-Bold.ttf`, so it
matches the app's own type.

## Regenerating the raster icons

`web/favicon.png` and `web/icons/*.png` are rendered from the mark. The
full-bleed icons carry an 11% margin; the maskable ones carry 23.5%,
because a maskable icon may be cropped to a circle of 80% diameter and
anything outside that can be cut.

```
pip install cairosvg
```

then render `stc-mark.svg` centred on a `#B8621B` tile with the mark in
`#F5F0E6`, at 32 (favicon), 180 (apple-touch), 192 and 512. The admin
console uses the same mark on `#2B2620` instead, so the two are telling
apart in a tab strip.
