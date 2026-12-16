# #12 — feat(services): audio volume, mute and outputs

Issue: https://github.com/alexander-friberg/satsuma/issues/12
Branch: `feat/12-audio`

## Goal

`shell/services/Audio.qml`: a data-only singleton for the default output's volume
and mute, the list of outputs with the active one, and switching output, updating
live when anything else changes them.

## References

- Design doc sections: §3.3 (quick settings: click toggles mute, scroll ±5%,
  right-click opens the Volume card), §4.3.3
- Mockup files: `cards.md` → Volume (slider with value, Mute switch, "Output" rows,
  the active one selected, click a row to switch)
- Tokens used: none (data only)
- Mockups to compare (for `visual-check`): none (the card is #25)

## API checked against the installed Quickshell 0.3.2

`quickshell-service-pipewire.qmltypes`: `Pipewire.ready`, `nodes`,
`defaultAudioSink` (read-only), `preferredDefaultAudioSink` (writable);
`PwNode` `id`, `name`, `description`, `nickname`, `isSink`, `isStream`, `audio`;
`PwNodeAudio` `volume` (writable, average), `muted` (writable); `PwObjectTracker`
(a node's audio properties are only live while tracked).

## Approach

1. `shell/services/Audio.qml` (singleton; Quickshell, Quickshell.Services.Pipewire):
   - `sink` = default output, `ready`, `volume` 0–1, `muted`.
   - `outputs`: `{ id, label, active }` for hardware sinks (not streams), label =
     description, else nickname, else name; pure `outputsOf(nodes, activeId)`.
   - `setVolume(v)` (clamped 0–1), `setMuted(m)`, `toggleMute()`, `setOutput(id)`
     (sets the preferred default sink).
   - `PwObjectTracker` on the sink.
   Scroll steps (±`scrollStep`) are the module's job: the module reads `volume` and
   calls `setVolume`.
2. Tests (scratchpad, live, silent because Alex's output is muted): values against
   `wpctl`, an external `wpctl set-volume` showing up in the service, `setVolume`
   read back with `wpctl`, clamping, the outputs list (live + fakes), then restore
   volume 1.00.

## New dependencies

None (pipewire / wireplumber already in use; moved to "in use" in
`docs/dependencies.md`).

## Edge cases to test

- Pipewire not ready / no output: `ready` false, volume 0, setters do nothing.
- Volume above 1 from elsewhere: `setVolume` clamps; the module clamps the display.
- Streams and sources are not outputs.
- Unknown output id: `setOutput` does nothing.

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. The service uses 0–1 (like Slider.qml), not 0–100 as the issue says.
2. Mute toggling wasn't exercised live: Alex's output is muted, and unmuting could
   play sound. It is one property write, the same mechanism as volume (tested).
3. Only one output exists on this machine, so switching outputs is tested with the
   current output and an unknown id only.
