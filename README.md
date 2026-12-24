# harbour-voice-input: voice input for Sailfish OS

Offline voice typing for **Sailfish OS** (Jolla phones). It adds voice typing to:

- **the Sailfish keyboard**: *English (voice)* and *Suomi (puhe)* layouts with a
  microphone key next to the comma key, and
- **Fingerterm**: round buttons for the microphone and for sending Enter after
  dictation, so a spoken command can run without touching the keyboard.

<p align="center">
<img src="screenshots/fingerterm-keyboard.jpg" width="300" alt="Fingerterm with the keyboard shown: the mic and auto-send buttons sit above the keyboard">
<img src="screenshots/fingerterm-listening.jpg" width="300" alt="Fingerterm with the keyboard hidden: the buttons sit in the bottom right corner">
</p>

*Fingerterm: buttons above the keyboard (left) and in the bottom right corner when the keyboard is hidden (right). Red mic = listening, green arrow = auto-send on.*

Tap the mic to start, speak, tap again to stop. Speech is recognised **offline**
by [Speech Note](https://github.com/mkiol/dsnote) (`harbour-dsnote`) through
its D-Bus API (`org.mkiol.Speech`); this package only provides the buttons.

Formerly called `sailfish-voice-input`; installing this package replaces the old one.

Unofficial: not affiliated with Jolla or the Speech Note project.

## Install

1. **Speech Note.** Install [Speech Note](https://github.com/mkiol/dsnote) (`harbour-dsnote`;
   its page lists where to get it for Sailfish OS, e.g. OpenRepos) and download speech-to-text models for the languages you want (Whisper base or small
   for accuracy, Vosk for live text while you speak). Start Speech Note once so it can
   set itself up.
2. **This package.** Download `harbour-voice-input-<version>-<release>.noarch.rpm` from the
   [latest release](../../releases/latest) and install it on the phone:

   ```sh
   devel-su pkcon install-local harbour-voice-input-*.noarch.rpm
   ```

3. **Keyboard.** Settings > Text input > Keyboards: enable **English (voice)** and/or
   **Suomi (puhe)**. Switch to the layout with the keyboard's layout switch (the language name on the space bar). If the layout
   does not appear, restart the keyboard:
   `systemctl --user restart maliit-server`
4. **Fingerterm.** Reopen Fingerterm to get its buttons.

Tested on Sailfish OS 5.2 (aarch64). The package is architecture independent (`noarch`).
It needs `jolla-keyboard`, `nemo-qml-plugin-dbus-qt5` and `python3-base`, which a normal
Sailfish OS installation has.

To remove it: `devel-su pkcon remove harbour-voice-input`. This also removes the buttons
from Fingerterm.

## Use

### Keyboard

Switch to a voice layout and tap the mic key. Live text is shown underlined while you
speak and is committed when you stop. A space is added before the text when needed.
There is no auto-send: press Enter yourself.

Each layout asks Speech Note for its own language (EN or FI) and prefers a Whisper model
for it (the largest installed), then a multilingual Whisper model, then any other model.

### Fingerterm

| Button | Action |
|---|---|
| Round mic | Tap to start, tap again to stop. The text is written to the terminal as if typed; a trailing full stop is dropped. Long-press to cancel. Listening stops (and the speech is discarded) when Fingerterm goes to the background. |
| Round arrow (left of the mic) | **Auto-send** on/off. When lit (green), Enter is pressed after each voice input. It is off each time Fingerterm starts. |
| Square arrow (left of auto-send) | Presses Enter. Shown only when auto-send is off and the keyboard is hidden. |

The buttons sit above the keyboard, and in the bottom right corner when the keyboard is
hidden. A bubble to their left shows what is heard and any errors. Fingerterm uses Speech
Note's default language, with the same Whisper preference as above.

Enter is sent 150 ms after the text, as a separate keypress, so programs that treat a
burst of input as a paste still see an Enter.

## How the Fingerterm part works

Fingerterm has no plugin API, so the package inserts a small `Loader` (between
`BEGIN/END sailfish-voice-input` comments) into `/usr/share/fingerterm/Main.qml`. It is
added when the package is installed, re-added after Fingerterm upgrades, and removed on
uninstall. If a Fingerterm update changes `Main.qml` so that the insertion point is gone,
the script refuses to change it and the buttons do not show; open an issue in that case.

Manual control:

```sh
devel-su harbour-voice-input-fingerterm apply|revert|status
```

## Build from source

On the phone (needs `rpm-build`):

```sh
v=$(sed -n 's/^Version:[[:space:]]*//p' rpm/harbour-voice-input.spec)
mkdir -p ~/rpmbuild/SOURCES
git archive --format=tar.gz --prefix=harbour-voice-input-$v/ -o ~/rpmbuild/SOURCES/harbour-voice-input-$v.tar.gz HEAD
rpmbuild -bb \
  --define '__os_install_post /usr/lib/rpm/brp-compress' \
  --define 'debug_package %{nil}' rpm/harbour-voice-input.spec
```

(`brp-strip-static-archive` fails on BusyBox, hence the `__os_install_post` override.)
The RPM is written to `~/rpmbuild/RPMS/noarch/`. Releases are built by GitHub Actions
when a `v*` tag is pushed (the tag must match `Version` in `rpm/harbour-voice-input.spec`).

## Contributing

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/):
`<type>(<optional scope>): <summary>`, with type one of `feat`, `fix`, `docs`, `test`,
`refactor`, `perf`, `build`, `ci`, `chore`, `revert` (see AGENTS.md). Enable the local
hook once per clone:

    git config core.hooksPath .githooks

## License

`keyboard/en_voice.qml` and `keyboard/fi_voice.qml` are derived from Jolla's English
layout (BSD-3-Clause, notice kept in the files). Everything else is MIT (see `LICENSE`).
