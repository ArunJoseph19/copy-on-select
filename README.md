# copy-on-select

<img src="icon/icon.png" width="128" alt="A mouse pointer drag-selecting a Mobius strip">

A tiny macOS background app: whatever you select with the mouse is copied to the clipboard.

It copies after a mouse drag or a double/triple click. It first asks the app for its selected text through the Accessibility API; if the app does not report one, it presses Cmd+C.

## Install

```bash
./build.sh
```

This builds `~/Applications/CopyOnSelect.app`, starts it, and registers it to start at login. Needs the Xcode command line tools (`xcode-select --install`).

On first run, switch on CopyOnSelect under System Settings > Privacy & Security > Accessibility. The app starts working within two seconds of that. A rebuild changes the app's signature, so `build.sh` clears the old permission and macOS asks again.

## Change it

Everything is in `main.swift`. To skip an app, add its bundle ID to `excludedApps` and run `./build.sh` again. Finder is skipped by default so dragging files does not copy them.

## Icon

`icon/make_icon.py` draws `icon/icon.svg`; `icon/render.swift` turns it into a PNG, and `iconutil` packs `AppIcon.icns`.

## Stop or remove

```bash
pkill -x CopyOnSelect
rm -rf ~/Applications/CopyOnSelect.app
```

Then remove it under System Settings > General > Login Items.

## Known limits

- Selecting text to paste over it replaces what was on the clipboard.
- Selections made with the keyboard are not copied.
- Dragging something that is not text can trigger a Cmd+C.
