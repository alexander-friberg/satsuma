pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// The app launcher (design doc §3.5, context-launcher.md; v2 spec §8, #99): a
// `satsuma-launcher` surface on the monitor that was focused when it opened, above
// everything, with no dim. Spotlight-style: a glass card `launcherWidth` wide,
// radius `radiusLauncher`, padding `launcherPadding`, `shadowLauncher`, centred,
// its top at `launcherTop` of the screen height. The search field takes the title
// slot and has the keyboard; then `APPLICATIONS` and up to `cardRowsVisible` result
// rows (app chip, name, kind; best first, the most used with an empty search (#151),
// the first selected, with `↵`); ↑/↓ move,
// Enter launches and closes, Esc or a click outside closes. Footer: the key hints
// under a separator.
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
                // Taken on opening, so the rows don't reorder while a launch closes the card.
                property var apps: []
                readonly property var results: Apps.search(field.text, surface.apps).slice(0, Theme.cardRowsVisible)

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
                        surface.apps = Apps.withUses();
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
                    padding: Theme.launcherPadding
                    cornerRadius: Theme.radiusLauncher
                    shadowY: Theme.shadowLauncherY
                    shadowBlur: Theme.shadowLauncherBlur
                    shadowColor: Theme.shadowLauncherColor
                    separated: false
                    titleControl: "none"
                    titleItem: SearchField {
                        id: field

                        width: Theme.launcherWidth - 2 * Theme.launcherPadding
                        onTextChanged: list.currentIndex = 0
                        onNavigate: delta => delta < 0 ? list.moveUp() : list.moveDown()
                        onAccepted: list.activate()
                        onCancelled: ShellState.closeLauncher()
                    }

                    Column {
                        width: Theme.launcherWidth - 2 * Theme.launcherPadding

                        SectionLabel {
                            visible: surface.results.length > 0
                            leftPadding: Theme.launcherLabelLeft
                            topPadding: Theme.launcherLabelTop
                            bottomPadding: Theme.launcherLabelBottom
                            text: "Applications"
                        }

                        RowList {
                            id: list

                            width: parent.width
                            result: true
                            // The search field keeps the keyboard; the cursor still shows.
                            cursorVisible: true
                            model: surface.results.map(a => ({ icon: a.glyph, label: a.name, status: a.kind }))
                            onActivated: i => surface.launch(i)
                        }

                        Separator {
                            width: parent.width
                            gapAbove: Theme.launcherFooterGap
                            gapBelow: Theme.launcherFooterGap
                        }

                        Row {
                            anchors.right: parent.right
                            spacing: Theme.launcherHintGap

                            Repeater {
                                model: ["↑↓ select", "↵ open", "esc close"]

                                Text {
                                    required property string modelData

                                    text: modelData
                                    color: Theme.textTertiary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontCaption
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
