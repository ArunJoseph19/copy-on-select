# copy-on-select

<img src="icon/icon.png" width="128" alt="A mouse pointer on a Mobius strip">

A tiny macOS background app: whatever you select with the mouse is copied to the clipboard. No Cmd+C.

It copies after a mouse drag or a double or triple click, in any app.

## Requirements

- macOS 13 or later (Apple silicon or Intel)
- Xcode command line tools. If `swiftc --version` prints nothing, run `xcode-select --install`.

## Install

```bash
git clone https://github.com/ArunJoseph19/copy-on-select.git
cd copy-on-select
./build.sh
```

`build.sh` compiles the app into `~/Applications/CopyOnSelect.app`, starts it, and registers it to start at login. It takes a few seconds.

Then give it permission, once:

1. macOS shows a prompt saying CopyOnSelect wants to control this computer. Click **Open System Settings**. If no prompt appears, open System Settings > Privacy & Security > Accessibility yourself.
2. Switch on **CopyOnSelect** in the list.

It starts working within two seconds. There is no window and no menu bar icon.

## Check it works

1. Drag across a few words in any app, then paste somewhere. The words appear.
2. Double-click a single word, then paste. That word appears.

## How it works

On mouse-up after a drag or a multi-click, it asks the frontmost app for its selected text through the macOS Accessibility API and puts that on the clipboard. Apps that do not report a selection (some browsers and Electron apps) get a Cmd+C pressed for them instead.

It does nothing while Finder is in front, so dragging files around does not put them on the clipboard.

## Keeping something you copied

Press Cmd+C yourself and the next selection is left alone. That lets you copy something, select other text, and paste over it:

1. Select the text you want and press Cmd+C.
2. Select the text you want to replace. This selection is not copied.
3. Paste.

After that one selection, copying on select carries on as normal.

## Update

```bash
cd copy-on-select
git pull
./build.sh
```

A rebuild changes the app's signature, so macOS forgets the permission. `build.sh` clears the old entry and macOS asks again: switch CopyOnSelect on once more.

## Change it

Everything is in `main.swift`, near the top:

| Setting | What it does | Default |
|---|---|---|
| `excludedApps` | Bundle IDs of apps to skip | Finder |
| `dragThreshold` | How far the mouse must move to count as a drag, in points | 5 |
| `copyDelay` | Wait after mouse-up before copying, in seconds | 0.15 |

To find an app's bundle ID:

```bash
osascript -e 'id of app "Slack"'
```

Edit, then run `./build.sh` again.

## Troubleshooting

- **Nothing is copied.** Check CopyOnSelect is switched on under Privacy & Security > Accessibility. If it is on and still does nothing, switch it off and on again, or run `./build.sh` and grant it afresh.
- **Is it running?** `pgrep -lx CopyOnSelect` prints a line when it is. Start it with `open ~/Applications/CopyOnSelect.app`.
- **It does not start at login.** Check it is listed under System Settings > General > Login Items & Extensions, and add it there if not.
- **An app beeps when I drag.** That app got a Cmd+C with nothing selected. Add its bundle ID to `excludedApps`.

## Known limits

- Selecting text to paste over it replaces what was on the clipboard, unless you pressed Cmd+C first (see above).
- Selections made with the keyboard (Shift and arrow keys) are not copied.
- Dragging something that is not text, such as a slider, can trigger a Cmd+C.
- Password fields do not report their contents, so nothing is copied from them.

## Uninstall

```bash
pkill -x CopyOnSelect
rm -rf ~/Applications/CopyOnSelect.app
tccutil reset Accessibility local.copy-on-select
```

Then remove CopyOnSelect under System Settings > General > Login Items & Extensions if it is still listed.

## Icon

`icon/make_icon.py` draws `icon/icon.svg`. `icon/render.swift` turns that into `icon/icon.png`, and `iconutil` packs `icon/AppIcon.icns`.
