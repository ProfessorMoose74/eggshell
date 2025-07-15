const { St, Clutter, GObject, Shell } = imports.gi;
const Main = imports.ui.main;
const PanelMenu = imports.ui.panelMenu;

const ExtensionUtils = imports.misc.extensionUtils;
const Me = ExtensionUtils.getCurrentExtension();

let eggshellButton;

const EggshellButton = GObject.registerClass(
class EggshellButton extends PanelMenu.Button {
    _init() {
        super._init(0.5, 'EGGSHELL Launcher');

        let icon = new St.Icon({
            icon_name: 'education-symbolic',
            style_class: 'system-status-icon'
        });
        this.add_child(icon);

        this.connect('button-press-event', this._launchElementalGenius);
    }

    _launchElementalGenius() {
        try {
            // This would launch the Elemental Genius web app or a native client
            Main.Util.spawn(['xdg-open', 'http://127.0.0.1:5000']);
        } catch (e) {
            Main.notify('Error launching Elemental Genius', e.message);
        }
    }
});

class Extension {
    constructor(uuid) {
        this._uuid = uuid;
    }

    enable() {
        console.log("EGGSHELL enabled");

        // Create and add the launcher button to the main panel
        eggshellButton = new EggshellButton();
        Main.panel.addToStatusArea(this._uuid, eggshellButton);

        // --- UI Customizations for Windows 11 Look ---
        // This is a simplified example. A full implementation would be more complex.
        
        // Center the app icons in the dash (dock)
        let dash = Main.overview.dash;
        if (dash) {
            dash.actor.add_style_class_name('eggshell-centered-dock');
        }
    }

    disable() {
        console.log("EGGSHELL disabled");
        
        eggshellButton.destroy();
        eggshellButton = null;

        let dash = Main.overview.dash;
        if (dash) {
            dash.actor.remove_style_class_name('eggshell-centered-dock');
        }
    }
}

function init(meta) {
    return new Extension(meta.uuid);
}