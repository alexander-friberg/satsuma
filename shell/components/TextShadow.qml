import QtQuick
import QtQuick.Effects
import qs.theme

// `shadowText` (v2 spec §1: 0 1 2, black .35) as a layer effect, for the inactive
// status that sits on the wallpaper without a scrim (#97):
//   layer.enabled: true
//   layer.effect: TextShadow {}
// An item drawn scaled passes its scale, so the shadow keeps its on-screen size.
MultiEffect {
    property real sourceScale: 1

    shadowEnabled: true
    shadowColor: Theme.shadowTextColor
    shadowHorizontalOffset: 0
    shadowVerticalOffset: Theme.shadowTextY / sourceScale
    blurMax: Math.ceil(Theme.shadowTextBlur / sourceScale)
    shadowBlur: 1
}
