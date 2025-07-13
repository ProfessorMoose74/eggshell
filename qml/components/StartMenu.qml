import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../themes"
import "." // Import local components directory

Rectangle {
    width: 550
    height: 600
    color: Qt.rgba(theme.surfaceColor.r, theme.surfaceColor.g, theme.surfaceColor.b, 0.85)
    radius: theme.borderRadius
    border.color: Qt.rgba(0, 0, 0, 0.1)

    // ... (BackdropBlur remains the same)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Pinned Applications Section (remains the same)
        Label {
            text: "Pinned Apps"
            // ...
        }
        GridView {
            // ...
        }

        // --- Educational Apps Section (Now a separate component) ---
        Label {
            text: "Educational Apps"
            font.bold: true
            color: theme.textColor
        }

        ElementalGeniusPromo {
            Layout.fillWidth: true
        }
    }
}