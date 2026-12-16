pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Default output volume / mute and the list of outputs (design doc §3.3: click
// toggles mute, scroll ±5%; cards.md → Volume card). Data only: no visuals.
// Pipewire through Quickshell; changes made elsewhere (keyboard keys, wpctl, other
// mixers) show up here live.
Singleton {
    id: root

    // The default output node, or null before Pipewire is ready / with no output.
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: Pipewire.ready && root.sink !== null && root.sink.audio !== null

    // 0–1 (Pipewire allows more; the shell's slider shows 0–1). 0 when not ready.
    readonly property real volume: root.ready ? root.sink.audio.volume : 0
    readonly property bool muted: root.ready && root.sink.audio.muted

    // Hardware outputs: { id, label, active }, in Pipewire's order. Pure part for
    // tests: anything with id, isSink, isStream, audio, description / nickname / name.
    function outputsOf(nodes: var, activeId: int): var {
        return nodes
            .filter(n => n.isSink && !n.isStream && n.audio)
            .map(n => ({
                id: n.id,
                label: n.description || n.nickname || n.name,
                active: n.id === activeId
            }));
    }

    // Through a `var`, as in Battery.qml: the module's type info doesn't let qmllint
    // see ObjectModel.values.
    readonly property var nodeModel: Pipewire.nodes
    readonly property var outputs: root.outputsOf(root.nodeModel.values, root.sink ? root.sink.id : -1)

    function setVolume(v: real): void {
        if (root.ready)
            root.sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function setMuted(m: bool): void {
        if (root.ready)
            root.sink.audio.muted = m;
    }

    function toggleMute(): void {
        root.setMuted(!root.muted);
    }

    // Make the output with this node id the default.
    function setOutput(id: int): void {
        const n = root.nodeModel.values.find(n => n.id === id);
        if (n)
            Pipewire.preferredDefaultAudioSink = n;
    }

    // A node's audio properties only stay live while it is tracked.
    PwObjectTracker {
        objects: [root.sink]
    }
}
