import Quickshell
import QtQuick
import qs.config

// Satsuma entry point. Modules (bar, overlay, cards) are added here by later issues.
Scope {
    // Touch the config singleton so a broken shell/config/ fails at startup.
    Component.onCompleted: console.debug("satsuma: reducedMotion =", Config.reducedMotion)
}
