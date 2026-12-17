pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services
import qs.theme

// The lock screen (#76): a Wayland session lock on every monitor while
// ShellState.locked. The password goes to PAM (`Config.lockPamService`); success
// unlocks, a failure clears the field and says why. The lock only ends through PAM.
//
// `satsuma previewLock` shows the same content in an ordinary window, nothing locked
// and no PAM, for checking the look.
//
// If the shell dies while locked, Hyprland keeps the session locked; with
// `misc.allow_session_lock_restore` (hypr/satsuma.lua) a restarted shell takes it
// over when `satsuma lock` is called again (it starts unlocked).
Scope {
    id: root

    // Text for a failed attempt (pure, for tests).
    function failureText(result: int): string {
        return result === PamResult.MaxTries ? "Too many tries" : "Wrong password";
    }

    PamContext {
        id: pam

        property string password: ""
        property var surface: null

        config: Config.lockPamService
        onResponseRequiredChanged: {
            if (pam.responseRequired) {
                pam.respond(pam.password);
                pam.password = "";
            }
        }
        onCompleted: result => {
            if (result === PamResult.Success) {
                // Ready for the next lock: the surfaces may be kept between locks.
                if (pam.surface) {
                    pam.surface.busy = false;
                    pam.surface.reset();
                }
                ShellState.locked = false;
            } else if (pam.surface) {
                pam.surface.busy = false;
                pam.surface.fail(root.failureText(result));
            }
        }
        onError: () => {
            if (pam.surface) {
                pam.surface.busy = false;
                pam.surface.fail("Couldn't check the password");
            }
        }
    }

    WlSessionLock {
        locked: ShellState.locked

        WlSessionLockSurface {
            color: Theme.scrim

            LockContent {
                id: content

                anchors.fill: parent
                wallpaper: Config.wallpaper
                Component.onCompleted: content.reset()
                onSubmitted: password => {
                    if (pam.active)
                        return;
                    content.busy = true;
                    pam.surface = content;
                    pam.password = password;
                    if (!pam.start()) {
                        pam.password = "";
                        content.busy = false;
                        content.fail("Couldn't check the password");
                    }
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow { // qmllint disable uncreatable-type
            id: preview

            required property ShellScreen modelData

            screen: preview.modelData
            visible: ShellState.lockPreview && Workspaces.isPrimary(preview.modelData)
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            // Full screen in screen coordinates, over the bar's reserved strips (#83;
            // tokens.md → reservedTop). The lint types lack the `margins` group.
            margins.top: -Theme.reservedTop // qmllint disable missing-property
            margins.bottom: -Theme.reservedBottom // qmllint disable missing-property
            color: Theme.scrim
            WlrLayershell.namespace: "satsuma-lock-preview"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: preview.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            LockContent {
                anchors.fill: parent
                wallpaper: Config.wallpaper
                // Preview: nothing is checked; Enter or Esc closes it.
                onSubmitted: ShellState.lockPreview = false
                onCancelled: ShellState.lockPreview = false
            }
        }
    }
}
