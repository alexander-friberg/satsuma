import QtQuick
import qs.theme

// An app's chip (v2 spec §6, §8): `appChipSize` 28, radius `radiusChip` 7, in
// `fillControl`, the app's Lucide glyph `iconAppChip` 16 in `textPrimary`. The
// notification tiles and the launcher's result rows use it.
Rectangle {
    property string icon

    implicitWidth: Theme.appChipSize
    implicitHeight: Theme.appChipSize
    radius: Theme.radiusChip
    color: Theme.fillControl

    Icon {
        anchors.centerIn: parent
        name: parent.icon
        size: Theme.iconAppChip
        color: Theme.textPrimary
    }
}
