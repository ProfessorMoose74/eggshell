// ... (imports and root rectangle definition)

RowLayout {
    // ...

    // --- Elemental Genius Trial Launcher ---
    Button {
        id: elementalGeniusLauncher
        text: "🎓"
        tooltip: "Start your Elemental Genius 30-Day Trial!"
        // Updated to call the C++ launcher
        onClicked: {
            appLauncher.launch("elemental-genius");
        }
        Layout.preferredWidth: 42
        Layout.preferredHeight: 42
        background: Rectangle {
            color: elementalGeniusLauncher.hovered ? Qt.rgba(theme.accentColor.r, theme.accentColor.g, theme.accentColor.b, 0.2) : "transparent"
            radius: theme.borderRadius
        }
    }
    
    // ... (rest of the file)
}