pragma Singleton
import QtQuick

// Android Material Design color system for EGGSHELL
// Based on Elemental Genius app color palette and Material Design 3

QtObject {
    id: materialTheme

    // Core brand colors from Elemental Genius
    readonly property color childPrimary: "#2196F3"      // Blue for child interface
    readonly property color childSecondary: "#FF9800"    // Orange for child accents
    readonly property color childAccent: "#4CAF50"       // Green for success/progress
    readonly property color parentPrimary: "#6A1B9A"     // Purple for parent interface
    readonly property color parentSecondary: "#E91E63"   // Pink for parent accents

    // Primary color palette
    readonly property color primary: childPrimary
    readonly property color primaryVariant: Qt.darker(primary, 1.2)
    readonly property color primaryLight: Qt.lighter(primary, 1.3)
    readonly property color onPrimary: "#FFFFFF"

    // Secondary color palette  
    readonly property color secondary: childSecondary
    readonly property color secondaryVariant: Qt.darker(secondary, 1.2)
    readonly property color secondaryLight: Qt.lighter(secondary, 1.3)
    readonly property color onSecondary: "#000000"

    // Accent colors
    readonly property color accent: childAccent
    readonly property color accentVariant: Qt.darker(accent, 1.1)
    readonly property color onAccent: "#FFFFFF"

    // Background colors
    readonly property color backgroundColor: "#FAFAFA"    // Light grey background
    readonly property color surface: "#FFFFFF"           // White surface
    readonly property color surfaceVariant: "#F5F5F5"    // Light surface variant
    readonly property color onBackground: "#212121"      // Dark text on background
    readonly property color onSurface: "#212121"         // Dark text on surface

    // Text colors
    readonly property color textColor: "#212121"         // Primary text (87% opacity)
    readonly property color textSecondary: "#757575"     // Secondary text (60% opacity)
    readonly property color textDisabled: "#BDBDBD"      // Disabled text (38% opacity)
    readonly property color textOnDark: "#FFFFFF"        // Text on dark backgrounds

    // System colors
    readonly property color error: "#F44336"             // Error red
    readonly property color errorVariant: "#D32F2F"      // Darker error
    readonly property color onError: "#FFFFFF"           // Text on error
    
    readonly property color warning: "#FF9800"           // Warning orange
    readonly property color onWarning: "#000000"         // Text on warning
    
    readonly property color success: "#4CAF50"           // Success green
    readonly property color onSuccess: "#FFFFFF"         // Text on success
    
    readonly property color info: "#2196F3"              // Info blue
    readonly property color onInfo: "#FFFFFF"            // Text on info

    // Border and divider colors
    readonly property color border: "#E0E0E0"            // Light border
    readonly property color borderDark: "#BDBDBD"        // Darker border
    readonly property color divider: "#E0E0E0"           // Divider line
    readonly property color outline: "#757575"           // Outline color

    // Shadow and overlay colors
    readonly property color shadow: "#000000"            // Shadow color
    readonly property color overlay: Qt.rgba(0, 0, 0, 0.5) // Overlay background
    readonly property color scrim: Qt.rgba(0, 0, 0, 0.32)  // Scrim overlay

    // Interactive states
    readonly property color hover: Qt.rgba(33, 33, 33, 0.04)    // Hover state
    readonly property color pressed: Qt.rgba(33, 33, 33, 0.12)  // Pressed state  
    readonly property color focus: Qt.rgba(33, 150, 243, 0.12)  // Focus state
    readonly property color selected: Qt.rgba(33, 150, 243, 0.08) // Selected state
    readonly property color disabled: Qt.rgba(0, 0, 0, 0.12)    // Disabled state

    // Elevation colors (for cards, etc.)
    readonly property color elevation1: "#FFFFFF"        // 1dp elevation
    readonly property color elevation2: "#FEFEFE"        // 2dp elevation  
    readonly property color elevation3: "#FDFDFD"        // 3dp elevation
    readonly property color elevation4: "#FCFCFC"        // 4dp elevation
    readonly property color elevation6: "#FBFBFB"        // 6dp elevation
    readonly property color elevation8: "#FAFAFA"        // 8dp elevation
    readonly property color elevation12: "#F9F9F9"       // 12dp elevation

    // Gradient definitions
    readonly property Gradient primaryGradient: Gradient {
        GradientStop { position: 0.0; color: primaryLight }
        GradientStop { position: 1.0; color: primary }
    }

    readonly property Gradient secondaryGradient: Gradient {
        GradientStop { position: 0.0; color: secondaryLight }
        GradientStop { position: 1.0; color: secondary }
    }

    readonly property Gradient backgroundGradient: Gradient {
        GradientStop { position: 0.0; color: Qt.lighter(backgroundColor, 1.02) }
        GradientStop { position: 1.0; color: backgroundColor }
    }

    // Typography scale (Material Design Type Scale)
    readonly property font headlineFont: Qt.font({
        family: "Roboto",
        pixelSize: 32,
        weight: Font.Normal
    })

    readonly property font titleFont: Qt.font({
        family: "Roboto", 
        pixelSize: 20,
        weight: Font.Medium
    })

    readonly property font subtitleFont: Qt.font({
        family: "Roboto",
        pixelSize: 16, 
        weight: Font.Normal
    })

    readonly property font bodyFont: Qt.font({
        family: "Roboto",
        pixelSize: 14,
        weight: Font.Normal
    })

    readonly property font captionFont: Qt.font({
        family: "Roboto",
        pixelSize: 12,
        weight: Font.Normal
    })

    readonly property font buttonFont: Qt.font({
        family: "Roboto",
        pixelSize: 14,
        weight: Font.Medium
    })

    // Shape and sizing
    readonly property real borderRadius: 8              // Standard border radius
    readonly property real borderRadiusSmall: 4         // Small border radius  
    readonly property real borderRadiusLarge: 16        // Large border radius
    readonly property real borderRadiusRound: 50        // Fully rounded

    readonly property real spacing: 8                   // Standard spacing unit
    readonly property real spacingSmall: 4              // Small spacing
    readonly property real spacingLarge: 16             // Large spacing
    readonly property real spacingXLarge: 24            // Extra large spacing

    readonly property real iconSize: 24                 // Standard icon size
    readonly property real iconSizeSmall: 16            // Small icon size
    readonly property real iconSizeLarge: 32            // Large icon size
    readonly property real iconSizeXLarge: 48           // Extra large icon size

    // Animation durations (Material Design motion)
    readonly property int animationFast: 100            // Fast animations
    readonly property int animationNormal: 200          // Normal animations  
    readonly property int animationSlow: 300            // Slow animations
    readonly property int animationSlowLarge: 500       // Slow animations for large objects

    // Accessibility colors (high contrast alternatives)
    readonly property color accessibilityPrimary: "#1565C0"      // Higher contrast primary
    readonly property color accessibilitySecondary: "#E65100"    // Higher contrast secondary
    readonly property color accessibilityText: "#000000"         // True black text
    readonly property color accessibilityBackground: "#FFFFFF"   // True white background

    // Dark theme variants (for future dark mode support)
    readonly property color darkBackground: "#121212"
    readonly property color darkSurface: "#1E1E1E"
    readonly property color darkOnBackground: "#FFFFFF"
    readonly property color darkOnSurface: "#FFFFFF"
    readonly property color darkPrimary: "#90CAF9"
    readonly property color darkSecondary: "#FFCC02"

    // Child-friendly color palette (bright, engaging colors)
    readonly property var childColors: [
        "#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4", 
        "#FFEAA7", "#DDA0DD", "#98D8C8", "#F7DC6F",
        "#BB8FCE", "#85C1E9", "#F8C471", "#82E0AA"
    ]

    // Educational category colors
    readonly property color mathColor: "#2196F3"         // Blue for math
    readonly property color scienceColor: "#4CAF50"      // Green for science  
    readonly property color languageColor: "#FF9800"     // Orange for language
    readonly property color artColor: "#E91E63"          // Pink for art
    readonly property color musicColor: "#9C27B0"        // Purple for music
    readonly property color socialColor: "#FF5722"       // Red-orange for social studies

    // Utility functions
    function getColorWithOpacity(color, opacity) {
        return Qt.rgba(color.r, color.g, color.b, opacity)
    }

    function getContrastingTextColor(backgroundColor) {
        // Simple contrast calculation
        var brightness = (backgroundColor.r * 299 + backgroundColor.g * 587 + backgroundColor.b * 114) / 1000
        return brightness > 0.5 ? textColor : textOnDark
    }

    function getChildColor(index) {
        return childColors[index % childColors.length]
    }

    function getCategoryColor(category) {
        switch (category.toLowerCase()) {
            case "math":
            case "mathematics":
                return mathColor
            case "science":
                return scienceColor
            case "language":
            case "reading":
            case "writing":
                return languageColor
            case "art":
            case "drawing":
                return artColor
            case "music":
                return musicColor
            case "social":
            case "history":
                return socialColor
            default:
                return primary
        }
    }

    // Elevation shadow configurations
    function getElevationShadow(elevation) {
        switch (elevation) {
            case 1:
                return { blur: 3, offset: 1, opacity: 0.12 }
            case 2:
                return { blur: 6, offset: 2, opacity: 0.16 }
            case 3:
                return { blur: 10, offset: 3, opacity: 0.19 }
            case 4:
                return { blur: 14, offset: 4, opacity: 0.25 }
            case 6:
                return { blur: 20, offset: 6, opacity: 0.30 }
            case 8:
                return { blur: 28, offset: 8, opacity: 0.32 }
            default:
                return { blur: 6, offset: 2, opacity: 0.16 }
        }
    }

    // Component-specific color schemes
    readonly property QtObject button: QtObject {
        readonly property color primary: materialTheme.primary
        readonly property color onPrimary: materialTheme.onPrimary
        readonly property color secondary: materialTheme.secondary
        readonly property color onSecondary: materialTheme.onSecondary
        readonly property color disabled: materialTheme.disabled
        readonly property color hover: materialTheme.hover
        readonly property color pressed: materialTheme.pressed
    }

    readonly property QtObject card: QtObject {
        readonly property color background: materialTheme.surface
        readonly property color border: materialTheme.border
        readonly property color shadow: materialTheme.shadow
        readonly property color hover: materialTheme.elevation2
    }

    readonly property QtObject input: QtObject {
        readonly property color background: materialTheme.surface
        readonly property color border: materialTheme.outline
        readonly property color focusBorder: materialTheme.primary
        readonly property color errorBorder: materialTheme.error
        readonly property color text: materialTheme.onSurface
        readonly property color placeholder: materialTheme.textSecondary
    }

    readonly property QtObject navigation: QtObject {
        readonly property color background: Qt.rgba(0, 0, 0, 0.9)
        readonly property color item: "transparent"
        readonly property color itemHover: materialTheme.hover
        readonly property color itemSelected: materialTheme.selected
        readonly property color text: materialTheme.textOnDark
        readonly property color icon: materialTheme.textOnDark
    }

    // Responsive breakpoints (for future responsive design)
    readonly property int breakpointSmall: 600
    readonly property int breakpointMedium: 960  
    readonly property int breakpointLarge: 1280
    readonly property int breakpointXLarge: 1920
}