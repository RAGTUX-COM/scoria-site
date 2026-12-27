---
title: Scoria plugins
description: Scoria's own plugins, an experiment — WebAssembly components that add commands and render fenced code blocks, with only the access their manifest asks for. Installing one, what it may do, and building one from the sample.
---

# Scoria plugins

> **Warning** Scoria plugins are an **experiment**. They came with release 0.8.1, and the
> interface will change before it is settled. Obsidian's own community plugins do not run in
> Scoria and never will; see [what differs from
> Obsidian](/docs/reference/differences/#not-ever).

A Scoria plugin is a WebAssembly component: one `scoria.wasm` file that runs the same on
Linux, Windows and macOS. It can add commands to the palette and render fenced code blocks
of its own languages. It cannot reach the disk, the network or the clock,
and it can read or change your notes only if its manifest asks to and you enable it.

## Installing one

A plugin lives where Obsidian keeps its plugins, in a folder named after the plugin's id:

```
<vault>/.obsidian/plugins/<id>/manifest.json
<vault>/.obsidian/plugins/<id>/scoria.wasm
```

Then open **Settings → Community plugins**. If the page has only **Exit Restricted mode**, the
vault is [restricted](#restricted-mode): press it and answer the question first. A Scoria
plugin is listed with a toggle, and under its name the access its manifest asks for ("May: read
the vault, edit the active note"). Turn it on and its commands appear in the command palette as `<Plugin name>:
<command>`, where you can bind hotkeys to them like any other command.

Scoria keeps the list of enabled Scoria plugins in its own file,
`.obsidian/scoria-community-plugins.json`, not in Obsidian's `community-plugins.json`:
Obsidian would try to load a `main.js` the folder does not have. The list is part of the
vault, so a synced vault brings the list with it, but nothing on it runs until you turn
Restricted mode off for that vault on that computer.

A plugin that cannot be loaded — a broken manifest, a file that is not a component, a
command id or a code-block language that is already taken — is reported in the status bar
and skipped. After replacing a plugin's `scoria.wasm`, turn it off and on again, or reopen
the vault.

## Restricted mode

**Plugins are off in every vault until you allow them, once for each vault on each computer.**
This is new in 0.9.0, and it includes vaults whose plugins ran before: a notice says that they
are not running, and your list of enabled plugins is kept. While a vault is restricted, no
plugin is loaded, and none of its commands, settings, menu rows or code blocks are there.

To allow them, open **Settings → Community plugins** and press **Exit Restricted mode**. Scoria
lists each plugin that would start and what it may do. If the list is long, scroll to its end,
then press **Turn on community plugins**. Do this only in a vault you trust. Your answer also
covers plugins that are enabled in the vault later, including ones a sync brings.

To stop them again, press **Turn on** in the **Restricted mode** row at the top of the same page.
Plugins stop at once, in every Scoria window with the vault open.

The answer is kept on your computer, not in the vault, so a vault that somebody sends you cannot
switch its own plugins on. A vault you move, rename or copy starts restricted again. Scoria does
not read Obsidian's own Restricted mode, so each app has its own switch. [Git in a
vault](/docs/app/git/#git-asks-first) asks in the same way.

## What a plugin may do

The manifest's `scoria` object names the access the plugin wants. Each one is off unless it
says `true`, and a key Scoria does not know stops the plugin loading rather than being
ignored:

```json
{
  "id": "example-plugin",
  "name": "Example Plugin",
  "version": "0.2.0",
  "scoria": {
    "apiVersion": 1,
    "readVault": true,
    "writeActiveNote": true,
    "pluginData": true
  }
}
```

| Key | What it allows |
|---|---|
| `readActiveNote` | Read the note you are looking at |
| `writeActiveNote` | Change the note you are looking at |
| `readVault` | Read any file in the vault, list the files, and ask the metadata cache about a note and where a link goes |
| `writeVault` | Change any file in the vault |
| `pluginData` | Keep its settings in its own `data.json` |

With none of them, a plugin can still add commands and post notices, and render code blocks.

**Your files stay yours.** A plugin reaches only the files the vault lists, never the
`.obsidian` folder or anything outside the vault, and it changes files that exist rather
than creating new ones. A note open in an editor is changed through that editor — it shows
at once, `Ctrl + Z` takes it back, and it is saved the way your own typing is — and a note
open in reading view is not changed at all. Any other file keeps its line endings and byte
order mark, is not written when the text did not change, and is left alone if something
else changed it while the command ran. A command's changes are made only when it finishes:
one that fails changes nothing.

**Time is limited.** A command has about a tenth of a second, the check that decides
whether the palette offers it about a hundredth. A plugin that runs past its time, or
crashes, is reported and started again, so its other commands keep working.

## Code blocks

A plugin can claim fence languages. In reading view, and in Live Preview while the cursor is
outside it, a fenced block in one of them is replaced by the Markdown the plugin makes from it,
drawn like the rest of the note:

````markdown
```chart
Apples: 3
Pears: 1.5
Kiwis: 0
```
````

becomes, with the sample plugin, a table with a bar for each line. If the plugin cannot
draw the block, the block's source is shown with the plugin's message, in the red a formula
that does not parse is drawn in.

A code block is drawn from the block alone: the plugin reads nothing from the vault while
it does it, so the same block always comes out the same and is not computed twice.
`mermaid`, `query` and `base` are Obsidian's
own languages, and no plugin can claim them.

## Building one

The repository has a sample plugin in `examples/community-plugin`, written in Rust. It
counts the words in the active note, appends a line to it, counts the words in the whole
vault (remembering the last total in its `data.json`), and draws `chart` blocks. To build
it you need the `wasm32-unknown-unknown` Rust target and `wasm-tools`:

```shell
cd examples/community-plugin
rustup target add wasm32-unknown-unknown
cargo build --release --target wasm32-unknown-unknown
wasm-tools component new target/wasm32-unknown-unknown/release/scoria_example_plugin.wasm -o scoria.wasm
```

Copy `manifest.json` and `scoria.wasm` into `.obsidian/plugins/example-plugin/` and enable
it. To start a plugin of your own, copy the sample, give it an id of letters, digits, `-`
and `_` that matches its folder, and ask only for the access it needs.

The interface is the WIT file `crates/scoria-plugin/wit/plugin.wit` (package
`scoria:plugin@0.1.0`). A plugin exports:

| Export | What Scoria asks |
|---|---|
| `commands()` | Its commands: an id, a name, and whether it has a check |
| `check(id, active-path)` | Whether the palette should offer a command now |
| `run(id, active-path)` | Run a command |
| `code-blocks()` | The fence languages it renders |
| `process(language, source, source-path)` | A block's Markdown, or a message saying why not |

and may call:

| Import | What it does |
|---|---|
| `vault.read(path)`, `vault.modify(path, text)` | Read and change a file, as its access allows. Text has `\n` line endings |
| `vault.files()` | Every file: path, size, created and modified times |
| `metadata.file(path)` | A note's links, embeds, tags, headings, sections, list items, blocks, frontmatter (as JSON) and footnotes, in the shape of Obsidian's `CachedMetadata` |
| `metadata.resolve(linktext, source)` | The file a link in a note points to |
| `data.load()`, `data.save(json)` | The plugin's `data.json`, the file an Obsidian plugin's `loadData` and `saveData` use; saved exactly as written |
| `workspace.notice(message)` | A message in the status bar |

## Not there yet

Views of a plugin's own, editor decorations and network access are not part of the interface.

Release 0.9.0 added settings tabs, rows in the file and editor menus, suggest modals, events and
`obsidian://` links. The tables above do not list them yet; the sample plugin's
[README](https://github.com/RAGTUX-COM/Scoria/tree/main/examples/community-plugin) shows how each
is used.
