import Quickshell
import QtQuick
import qs.config
import qs.theme
import qs.modules

// Satsuma entry point. Modules (overlay, cards) are added here by later issues.
Scope {
    Bar {}

    // Touch the singletons so a broken config or theme fails at startup.
    Component.onCompleted: console.debug("satsuma: reducedMotion =", Config.reducedMotion,
        "durations =", Theme.durFast, Theme.durNormal, Theme.durMax, Theme.stagger,
        "icon =", Theme.icon("wifi"))
}
