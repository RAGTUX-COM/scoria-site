# scoria.cc

The informational site and the manual for
[Scoria](https://github.com/RAGTUX-COM/Scoria), built to static files.

```
npm install     # one dependency: marked
npm run build   # -> dist/scoria
npm run serve   # build, then serve it on http://localhost:4321/
npm run watch   # the same, rebuilding on every change
```

With [jig](https://github.com/RAGTUX-COM/jig), `jig build`, `jig serve` and
`jig serve --watch` do the same (`jig serve -p 8080` for another port), and
`jig` alone lists every recipe in the `jigfile`.

This repository was the `site/` folder of Scoria's until 2026-12-13, and its
history up to then is that folder's; before 2026-10-20 the pages were
`ragtux.com/sites/scoria`, served at `scoria.ragtux.com`. Paths below such as
`crates/scoria/...` and `docs/...` are Scoria's repository. `jig media`,
`jig marks`, `jig releases` and `jig social` copy from a checkout of it,
`../scoria` unless `SCORIA_REPO` names another, and `jig sync` runs all four.

The build exits 1 if any internal link or in-page anchor does not resolve, so
a cross-reference into the manual cannot rot unnoticed.

## Why the builder is vendored

`build.mjs`, `lib/` and `shared/` are a copy of the builder in the
`ragtux.com` repository, which also builds `ragtux.com` and
`lapstack.ragtux.com`. They are kept **byte-identical on purpose**, so a fix
made on either side can be copied across whole rather than merged, with two
deliberate exceptions:

- `package.json` names this copy and defaults its scripts to the one site.
- `lib/highlight.mjs` highlights `scoria` as a shell command, where the other
  copy knows `lapstack`.

As of 2026-12-14 this copy is also **ahead** of ragtux.com's, by three changes
meant to go back across whole: `lib/template.mjs` has the rail shell
(`"shell": "rail"`, below), which renders nothing different for a site that does
not ask for it; `build.mjs` writes `<lastmod>` into the sitemap from each page's
last commit; and `build.mjs`'s preview server keeps to the site's own folder.
Copy `build.mjs` and `lib/template.mjs` to ragtux.com (and to weep-site, which
shares the builder) to make the copies identical again.

The alternative — flattening `sites/scoria/` to the repository root and
editing `build.mjs` to match — would have bought a shorter path at the cost of
a permanent diff against the upstream builder. Hence the slightly redundant
`sites/scoria/`.

## Layout

```
build.mjs              routes, assets, search index, sitemap, link check
lib/markdown.mjs       front matter, marked renderer (anchors, callouts, TOC)
lib/highlight.mjs      dependency-free highlighter (shell, rust, json, lua, toml)
lib/template.mjs       the page shell: top bar or rail, sidebar, on-this-page, pager, footer
shared/                copied into /assets — site.css, site.js, Fira fonts
sites/scoria/site.json host, nav, sidebar order, footer, the CTA button
sites/scoria/content/  the pages; .md is rendered, .html is passed through
sites/scoria/content/releases.html  a copy of Scoria's docs/releases.html, by `jig releases`
sites/scoria/assets/   logo.svg, logo-small.svg, favicon.svg, wordmark.svg, og.jpg, scoria.css, platform.js and Inter, over shared/
sites/scoria/assets/img/app/  Scoria's README's recordings, copied by `jig media`
dist/scoria/           the output to deploy (gitignored)
```

A page at `content/docs/app/files.md` is served at `/docs/app/files/`. Front
matter takes `title`, `description`, `layout` (`doc` or `page`) and `noindex`;
pages under `/docs` default to the `doc` layout. The sidebar order lives in
`site.json`, and the prev/next pager follows it, so a new page has to be added
there to be reachable.

## The look

`shared/site.css` is the vendored builder's stylesheet and is not edited here.
Everything that makes scoria.cc look like Scoria rather than like ragtux.com is
in `sites/scoria/assets/scoria.css`, which the page loads after it: the type,
the neutral ramp, and the geometry.

The short version of what it does — the long version is the comment at the top
of the file:

- **A rail, not a top bar.** `site.json` asks for `"shell": "rail"`: the mark
  and wordmark, the search, Manual and Releases, and the manual's contents run
  down the left edge — the whole manual on a manual page, "Getting started"
  elsewhere — with Download and the theme switch at its foot. On a phone the
  rail folds into a top bar and a drawer. The brand appears once per page, in
  the rail; the home page's hero no longer repeats the mark.
- **A ground, not a fill.** Behind everything, fixed: a fine grain, the porous
  stone the app is named for, and the ember glow the social card is lit with
  (`#ff5721`, low on the left). Both stay far below the contrast of the text.
- **Inter**, the same faces the application bundles, so the manual and the app
  read as one product. Fira Mono stays, and carries every micro-label: card
  kickers, rail headings, badges, table headers, the code-block language.
- **A warm neutral ramp** — near-black rather than blue-grey in the dark theme,
  paper rather than white in the light one. The accent hues are untouched; they
  are the ones fixed in `docs/scoria/Scoria.md`.
- **Chrome removed.** Cards drop their fill and their box for a single hairline
  above them, which is also what makes the grid safe to wrap: a row of four
  cards in three columns leaves no half-empty panel behind. Section rules run
  the full width of the window, radii drop to 3 px, and the structure is the
  lines and the whitespace.
- **One loud thing per page.** The primary action is ink on paper, inverted,
  rather than an orange button, so the orange left on the page is the links and
  the kickers.

## The type

`assets/fonts/inter-{400,500,600}.woff2` and `inter-400-italic.woff2` are
subset from the TTFs the app bundles, `crates/scoria/assets/fonts` in Scoria's
repository, to Latin plus the punctuation, arrows and marks the content uses —
about 26 KB a face. 700 maps to 600 on purpose: Inter's SemiBold is already the
weight the headings want. Inter is under the SIL Open Font License, and
`assets/fonts/LICENSE-Inter.txt` ships beside the faces, as Fira's does in
`shared/fonts/`.

To cut them again after changing the subset:

```
nix-shell -p 'python3.withPackages (ps: [ ps.fonttools ps.brotli ps.zopfli ])'
U="U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,\
U+2074,U+20AC,U+2122,U+2190-2199,U+21B5,U+2212,U+2215,U+2248,U+2260,U+2264-2265,\
U+2502,U+2505,U+25A0-25A1,U+25B6,U+25CF,U+2605,U+2610-2611,U+2630,U+2713-2714,\
U+2717,U+2726,U+FEFF,U+FFFD"
pyftsubset ../scoria/crates/scoria/assets/fonts/Inter-Regular.ttf --unicodes="$U" \
  --layout-features=kern,liga,calt,tnum,ccmp,mark,mkmk \
  --flavor=woff2 --output-file=sites/scoria/assets/fonts/inter-400.woff2
```

## The recordings

`assets/img/app/` is a copy of `docs/img/app/` in Scoria's repository — the GIFs and screenshots
its README is illustrated with, made by `tools/readme-recording` over the control socket. The
builder publishes what is under `assets/`, so they have to live here too; `jig media`
re-cuts the copy, the way the logo's copies are re-cut from the master. Change a recording at
the source, not here.

They are 3.5 MB together and every one is `loading="lazy"` with its intrinsic `width` and
`height` in the markup, so a page costs its text until the reader scrolls to the figure, and
nothing reflows when the bytes land. `figure.shot` in `scoria.css` is what styles them.

## The one script

`assets/platform.js` (listed in `site.json`'s `scripts`) points the download buttons at the
visitor's platform: it rewrites the `[data-dl-main]` button's href and label, and marks the
matching `.dl-grid` card `[data-you]`. Every address in the markup is already a working direct
download and Linux is what ships in the HTML, so with JavaScript off the pages stand as
written. Android and iOS deliberately match nothing — there is no build for either.

## The marks

`assets/logo.svg` is the full mark, a byte-for-byte copy of
`docs/img/marks/clast-orange.svg` in Scoria's repository. The pages show
`assets/logo-small.svg` instead, in the rail: a copy of
`docs/img/marks/clast-small-orange.svg`, the version simplified for small sizes.
`assets/favicon.svg` is a copy of `docs/img/marks/favicon.svg`, which Scoria's
`tools/app-icons/cut.py` writes beside the app icons: the same small cut, on a rounded square
of paper. `jig marks` copies all three, and the wordmark below; change a mark at the source, not here.
The plate is paper rather than the
near-black the old mark sat on: the outline is `#221f1f` and disappears into a
dark tile. The accent tokens in `assets/scoria.css` are the marks' own inks;
the palette is fixed in `docs/scoria/Scoria.md`.

`assets/wordmark.svg` is a copy of `docs/img/marks/wordmark.svg`, Anya's
wordmark as one white path. The rail sets it beside the mark as a CSS mask, so it
takes the heading ink on either theme and the file stays a byte copy.

## The share image

`assets/og.jpg` is the link preview (`og:image`, named by `ogImage` in
`site.json`): `docs/img/social-preview.png` in Scoria's repository, cut by
`jig social` to the 1200x630 previews ask for, and to a JPEG because WhatsApp
drops a preview over about 300 KB (the PNG is 507 KB, the cut about 90).
Change the card at the source and re-cut.

## The release notes

`content/releases.html` is a copy of `docs/releases.html` in Scoria's repository. The app
compiles that file in and shows the running version's section under "Show release notes", so
the notes are written there, with the version bump, and `jig releases` brings them here.

## Deploying

`dist/scoria` is plain static files. `404.html`, `robots.txt`, `sitemap.xml`
and `search-index.json` are generated; search is client-side against that
index, and there is no server. scoria.cc is served by the Hostinger VPS
(NixOS, `hosts/vps` in `~/bstore2/raga/nix`): nginx from `/var/www/scoria.cc`,
a certificate from Let's Encrypt, DNS-only — no proxy in front, as the privacy
page says. From the nix repository, `jig deploy scoria` builds and rsyncs
this site, and `jig rebuild vps` applies the server configuration.
