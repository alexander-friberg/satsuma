import QtQuick
import qs.theme

// Section label in a card or the launcher (v2 spec §6 → Section label; #95):
// uppercase, `fontCaption` 600, `textTertiary` ("OUTPUT", "KNOWN NETWORK").
Text {
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontCaption
    font.weight: Theme.fontWeightSemiBold
    font.capitalization: Font.AllUppercase
    color: Theme.textTertiary
}
