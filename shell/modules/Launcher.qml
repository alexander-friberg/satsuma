pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// The app launcher (design doc §3.5, context-launcher.md): a `satsuma-launcher`
// surface on the monitor that was focused when it opened, above everything, with no
// blur or dim. The card is `launcherWidth` wide, centred, its top at `launcherTop`
// of the screen height. The search field takes the title slot and has the keyboard;
// up to `cardRowsVisible` results (best first, the first selected); ↑/↓ move, Enter
// launches and closes, Esc or a click outside closes. Footer: the key hints.
// Opened by IPC `satsuma toggleLauncher` (SUPER + Space, bound from #32 on).
Scope {
    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor

            required property ShellScreen modelData

            PanelWindow { // qmllint disable uncreatable-type
                id: surface

                readonly property bool here: ShellState.launcherOpen && ShellState.launcherScreen === monitor.modelData.name
                readonly property var results: Apps.search(field.text, null).slice(0, Theme.cardRowsVisible)

                function launch(index: int): void {
                    const app = surface.results[index];
                    if (app && Apps.launch(app.id))
                        ShellState.closeLauncher();
                }

                screen: monitor.modelData
                visible: surface.here || card.opacity > 0
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                // Full screen in screen coordinates, over the bar's reserved strips (#83;
                // tokens.md → reservedTop). The lint types lack the `margins` group.
                margins.top: -Theme.reservedTop // qmllint disable missing-property
                margins.bottom: -Theme.reservedBottom // qmllint disable missing-property
                WlrLayershell.namespace: "satsuma-launcher"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: surface.here ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                onHereChanged: {
                    if (surface.here) {
                        field.text = "";
                        list.currentIndex = 0;
                        card.open();
                        field.focusInput();
                    } else {
                        card.close();
                    }
                }

                // A click outside the card closes it.
                MouseArea {
                    anchors.fill: parent
                    onClicked: ShellState.closeLauncher()
                }

                // Clicks on the card's empty parts stay in it (under the card's controls).
                MouseArea {
                    x: card.x
                    y: card.y
                    width: card.width
                    height: card.height
                }

                Card {
                    id: card

                    x: (parent.width - width) / 2
                    y: parent.height * Theme.launcherTop
                    width: Theme.launcherWidth
                    origin: Qt.point(width / 2, 0)
                    titleControl: "none"
                    titleItem: SearchField {
                        id: field

                        width: Theme.launcherWidth - 2 * Theme.cardPadding
                        onTextChanged: list.currentIndex = 0
                        onNavigate: delta => delta < 0 ? list.moveUp() : list.moveDown()
                        onAccepted: list.activate()
                        onCancelled: ShellState.closeLauncher()
                    }

                    Column {
                        width: Theme.launcherWidth - 2 * Theme.cardPadding
                        spacing: Theme.cardItemGap

                        RowList {
                            id: list

                            width: parent.width
                            inCard: true
                            // The search field keeps the keyboard; the cursor still shows.
                            cursorVisible: true
                            model: surface.results.map(a => ({ icon: a.glyph, label: a.name, status: a.category }))
                            onActivated: i => surface.launch(i)
                        }

                        Row {
                            anchors.right: parent.right
                            spacing: Theme.launcherHintGap

                            Repeater {
                                model: ["↑↓ select", "Enter launch", "Esc close"]

                                Text {
                                    required property string modelData

                                    text: modelData
                                    color: Theme.textMuted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontTiny
                                    font.weight: Theme.fontWeight
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
