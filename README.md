# harbour-voice-input: voice input for Sailfish OS

Offline voice typing for **Sailfish OS** (Jolla phones). It adds voice typing to:


- **the Sailfish keyboard**: *English (voice)* and *Suomi (puhe)* layouts with a
  microphone key next to the comma key, and
- **Fingerterm**: a round microphone button above its built-in keyboard (in the bottom right corner when the keyboard is hidden).

Tap the mic to start, speak, tap again to stop. Speech is recognised **offline**
by [Speech Note](https://github.com/mkiol/dsnote) (`harbour-dsnote`) through
its D-Bus API (`org.mkiol.Speech`); this package only provides the buttons.

Formerly called `sailfish-voice-input`; installing this package replaces the old one.

## Setup

1. Install Speech Note (OpenRepos) and download speech-to-text models for
   English and/or Finnish in it (Whisper base/small for accuracy, Vosk for live text).
2. Install this package: `devel-su pkcon install-local harbour-voice-input-*.noarch.rpm`
3. Settings > Text input > Keyboards: enable **English (voice)** and/or **Suomi (puhe)**.
   Restart the keyboard if it does not appear: `systemctl --user restart maliit-server`
4. Reopen Fingerterm to get its mic button.

## Details

- Keyboard: each layout asks Speech Note for its own language (EN/FI), preferring a Whisper model for that language (largest installed), then a multilingual Whisper model, then any other model. Live partial text is shown underlined (preedit) while you speak,
  then committed. A space is added before the text when needed.
- Fingerterm: uses Speech Note's default language (same Whisper preference). Text is written to the terminal as if typed; a trailing full
  stop is dropped. Long-press the mic to cancel.
  The round arrow button left of the mic toggles **auto-send**: when lit (green), Enter is pressed
  after each voice input. It is off each time Fingerterm starts.
  With auto-send off and the keyboard hidden, a third button (a square Enter key) appears to the left
  so Enter can still be pressed.
- Fingerterm has no plugin API, so the package inserts a small `Loader`
  (between `BEGIN/END sailfish-voice-input` comments) into
  `/usr/share/fingerterm/Main.qml`. It is re-added after Fingerterm upgrades
  and removed on uninstall. Manual control:
  `devel-su harbour-voice-input-fingerterm apply|revert|status`

## License

`keyboard/en_voice.qml` is derived from Jolla's English layout (BSD-3-Clause).
Everything else is MIT.
