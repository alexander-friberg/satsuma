pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the sound card (cards.md → Sound; v2 spec §7, #96): the capsule slider
// (volume glyph) with its value, a "Mute" row with a toggle (on = muted), a
// separator, then `OUTPUT` and the hardware outputs as plain-icon rows, the active
// one with a check; a click switches to it.
Column {
    id: root

    // Lucide glyph for an output, from its name (pure, for tests).
    function glyphOf(label: string): string {
        return /head(phone|set)|earbud|airpod|buds/i.test(label) ? "headphones" : "speaker";
    }

    // Row model for the outputs (pure, for tests).
    function rowsOf(outputs: var): var {
        return outputs.map(o => ({ icon: root.glyphOf(o.label), label: o.label, checked: o.active }));
    }

    width: Theme.cardWidth - 2 * Theme.cardPadding
    spacing: Theme.cardItemGap

    Slider {
        width: parent.width
        icon: Audio.muted ? "volume-x" : "volume-2"
        showValue: true
        value: Audio.volume
        enabled: Audio.ready
        onMoved: v => Audio.setVolume(v)
    }

    Item {
        width: parent.width
        height: Theme.cardControlRowHeight

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Mute"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontRow
            font.weight: Theme.fontWeight
        }

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Audio.muted
            enabled: Audio.ready
            onToggled: Audio.toggleMute()
        }
    }

    // Separator, `OUTPUT` and its rows; `cardSectionGap` either side of the
    // separator (the column's item gap is part of the one above).
    Column {
        visible: Audio.outputs.length > 0
        width: parent.width
        topPadding: Theme.cardSectionGap - Theme.cardItemGap

        Separator {
            width: parent.width
        }

        SectionLabel {
            topPadding: Theme.cardSectionGap
            bottomPadding: Theme.cardLabelGap
            text: "Output"
        }

        RowList {
            width: parent.width
            inCard: true
            model: root.rowsOf(Audio.outputs)
            currentIndex: Audio.outputs.findIndex(o => o.active)
            onActivated: i => Audio.setOutput(Audio.outputs[i].id)
        }
    }
}
