import {Extension, InjectionManager} from 'resource:///org/gnome/shell/extensions/extension.js';
import {AuthPrompt} from 'resource:///org/gnome/shell/gdm/authPrompt.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

function setNameVisible(authPrompt, visible) {
    const label = authPrompt?._userWell?.get_child()?._label;
    if (label)
        label.visible = visible;
}

export default class HideLockScreenNameExtension extends Extension {
    enable() {
        this._injections = new InjectionManager();
        // setUser() builds a new avatar + name widget on every prompt reset.
        this._injections.overrideMethod(AuthPrompt.prototype, 'setUser', original =>
            function (...args) {
                original.apply(this, args);
                setNameVisible(this, false);
            });
        setNameVisible(Main.screenShield?._dialog?._authPrompt, false);
    }

    // unlock-dialog is in session-modes because the name only appears there.
    disable() {
        this._injections.clear();
        this._injections = null;
        setNameVisible(Main.screenShield?._dialog?._authPrompt, true);
    }
}
