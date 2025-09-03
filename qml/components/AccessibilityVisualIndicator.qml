import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "../themes"

// Visual indicator for sound events - accessibility for hearing impaired
Rectangle {
    id: visualIndicator
    width: 120
    height: 120
    radius: 60
    color: "transparent"
    visible: false
    z: 1000 // Always on top

    // Properties
    property string soundType: "speech" // speech, music, effect, notification, instruction
    property string intensity: "medium" // low, medium, high
    property string visualType: "pulse" // pulse, wave, glow, bounce, flash
    property color indicatorColor: "#2196F3"
    property string description: ""
    property int duration: 2000
    property bool isActive: false

    // Animation values
    property real animationValue: 0.0
    property real scaleValue: 0.0
    property real opacityValue: 0.0

    // Position based on sound type
    function getPositionForSoundType(type) {
        var screenWidth = parent.width
        var screenHeight = parent.height
        
        switch (type) {
            case "speech":
            case "instruction":
                return { x: screenWidth / 2 - width / 2, y: 100 } // Top center
            case "notification":
                return { x: screenWidth - width - 20, y: 80 } // Top right
            case "music":
                return { x: screenWidth / 2 - width / 2, y: screenHeight - 150 } // Bottom center
            case "effect":
                return { x: screenWidth / 2 - width / 2, y: screenHeight / 2 - height / 2 } // Center
            default:
                return { x: screenWidth / 2 - width / 2, y: screenHeight / 2 - height / 2 }
        }
    }

    // Get icon for sound type
    function getIconForSoundType(type) {
        switch (type) {
            case "speech": return "💬"
            case "music": return "🎵"
            case "effect": return "✨"
            case "notification": return "🔔"
            case "instruction": return "📢"
            default: return "🔊"
        }
    }

    // Main visual container
    Rectangle {
        id: mainIndicator
        anchors.centerIn: parent
        width: parent.width
        height: parent.height
        radius: parent.radius
        color: indicatorColor
        opacity: opacityValue
        scale: scaleValue

        // Drop shadow
        layer.enabled: true
        layer.effect: DropShadow {
            horizontalOffset: 0
            verticalOffset: 4
            radius: 12
            samples: 25
            color: Qt.rgba(0, 0, 0, 0.3)
            transparentBorder: true
        }

        // Icon display
        Text {
            id: iconText
            anchors.centerIn: parent
            text: getIconForSoundType(soundType)
            font.pixelSize: 32
            color: "white"
            style: Text.Outline
            styleColor: "black"
        }

        // Ripple effect for pulse animation
        Rectangle {
            id: rippleEffect
            anchors.centerIn: parent
            width: parent.width * 1.5
            height: parent.height * 1.5
            radius: width / 2
            color: indicatorColor
            opacity: 0
            visible: visualType === "pulse" || visualType === "wave"

            PropertyAnimation on opacity {
                id: rippleOpacityAnim
                running: false
                from: 0.7
                to: 0
                duration: 1200
                loops: Animation.Infinite
            }

            PropertyAnimation on scale {
                id: rippleScaleAnim
                running: false
                from: 0.8
                to: 1.3
                duration: 1200
                loops: Animation.Infinite
                easing.type: Easing.OutCubic
            }
        }

        // Flash overlay for flash animation
        Rectangle {
            id: flashOverlay
            anchors.fill: parent
            radius: parent.radius
            color: "white"
            opacity: 0
            visible: visualType === "flash"

            PropertyAnimation on opacity {
                id: flashAnim
                running: false
                from: 0
                to: 0.8
                duration: 100
                loops: Animation.Infinite
                onFinished: {
                    PropertyAnimation {
                        target: flashOverlay
                        property: "opacity"
                        from: 0.8
                        to: 0
                        duration: 100
                    }.start()
                }
            }
        }
    }

    // Description text
    Rectangle {
        id: descriptionContainer
        anchors.top: mainIndicator.bottom
        anchors.topMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(descriptionText.width + 16, 100)
        height: descriptionText.height + 12
        radius: 15
        color: Qt.rgba(0, 0, 0, 0.8)
        visible: description !== "" && opacityValue > 0
        opacity: opacityValue

        Text {
            id: descriptionText
            anchors.centerIn: parent
            text: description
            color: "white"
            font.pixelSize: 12
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            maximumLineCount: 2
            wrapMode: Text.WordWrap
        }
    }

    // Animation controllers
    PropertyAnimation {
        id: fadeInAnim
        target: visualIndicator
        property: "opacityValue"
        from: 0
        to: 1
        duration: 300
        easing.type: Easing.OutQuart
    }

    PropertyAnimation {
        id: scaleInAnim
        target: visualIndicator
        property: "scaleValue"
        from: 0.5
        to: 1
        duration: 300
        easing.type: Easing.OutBack
    }

    PropertyAnimation {
        id: fadeOutAnim
        target: visualIndicator
        property: "opacityValue"
        from: 1
        to: 0
        duration: 300
        easing.type: Easing.InQuart
        onFinished: {
            visualIndicator.visible = false
            isActive = false
        }
    }

    PropertyAnimation {
        id: scaleOutAnim
        target: visualIndicator
        property: "scaleValue"
        from: 1
        to: 0.8
        duration: 300
        easing.type: Easing.InBack
    }

    // Main animation timers
    Timer {
        id: mainAnimationTimer
        interval: duration - 600 // Duration minus fade out time
        onTriggered: stopVisualization()
    }

    Timer {
        id: pulseTimer
        interval: 1200
        repeat: true
        running: false
        onTriggered: {
            if (visualType === "pulse") {
                createPulseEffect()
            }
        }
    }

    // Bounce animation
    SequentialAnimation {
        id: bounceAnim
        running: false
        loops: Animation.Infinite
        
        PropertyAnimation {
            target: mainIndicator
            property: "y"
            from: 0
            to: -20
            duration: 300
            easing.type: Easing.OutQuart
        }
        
        PropertyAnimation {
            target: mainIndicator
            property: "y"
            from: -20
            to: 0
            duration: 300
            easing.type: Easing.InQuart
        }
        
        PropertyAnimation {
            target: mainIndicator
            property: "y"
            from: 0
            to: -10
            duration: 200
            easing.type: Easing.OutQuart
        }
        
        PropertyAnimation {
            target: mainIndicator
            property: "y"
            from: -10
            to: 0
            duration: 200
            easing.type: Easing.InQuart
        }
    }

    // Glow animation
    PropertyAnimation {
        id: glowAnim
        target: mainIndicator
        property: "opacity"
        from: 0.3
        to: 1
        duration: 800
        loops: Animation.Infinite
        easing.type: Easing.InOutSine
    }

    // Wave rotation animation
    PropertyAnimation {
        id: waveAnim
        target: mainIndicator
        property: "rotation"
        from: 0
        to: 360
        duration: 1000
        loops: Animation.Infinite
        easing.type: Easing.Linear
    }

    // Public functions
    function showVisualization(config) {
        // Set configuration
        soundType = config.soundType || "speech"
        intensity = config.intensity || "medium"
        visualType = config.visualType || "pulse"
        indicatorColor = config.color || "#2196F3"
        description = config.description || ""
        duration = config.duration || 2000

        // Position indicator
        var pos = getPositionForSoundType(soundType)
        x = pos.x
        y = pos.y

        // Show indicator
        visible = true
        isActive = true

        // Start animations
        fadeInAnim.start()
        scaleInAnim.start()
        startMainAnimation()
        mainAnimationTimer.start()
    }

    function startMainAnimation() {
        switch (visualType) {
            case "pulse":
                rippleOpacityAnim.start()
                rippleScaleAnim.start()
                pulseTimer.start()
                break
            case "wave":
                rippleOpacityAnim.start()
                rippleScaleAnim.start()
                waveAnim.start()
                break
            case "glow":
                glowAnim.start()
                break
            case "bounce":
                bounceAnim.start()
                break
            case "flash":
                flashAnim.start()
                break
            default:
                rippleOpacityAnim.start()
                rippleScaleAnim.start()
        }
    }

    function stopVisualization() {
        // Stop all animations
        rippleOpacityAnim.stop()
        rippleScaleAnim.stop()
        pulseTimer.stop()
        bounceAnim.stop()
        glowAnim.stop()
        waveAnim.stop()
        flashAnim.stop()

        // Fade out
        fadeOutAnim.start()
        scaleOutAnim.start()
    }

    function createPulseEffect() {
        if (!isActive) return
        
        // Create additional pulse rings
        var pulseRing = Qt.createQmlObject(`
            import QtQuick
            Rectangle {
                width: 120
                height: 120
                radius: 60
                color: "${indicatorColor}"
                opacity: 0.6
                anchors.centerIn: parent
                
                PropertyAnimation on opacity {
                    from: 0.6
                    to: 0
                    duration: 1000
                    running: true
                    onFinished: parent.destroy()
                }
                
                PropertyAnimation on scale {
                    from: 1
                    to: 2
                    duration: 1000
                    running: true
                    easing.type: Easing.OutCubic
                }
            }
        `, visualIndicator)
    }

    // Accessibility integration
    Accessible.role: Accessible.AlertMessage
    Accessible.name: "Sound visualization: " + description
    Accessible.description: "Visual indicator for " + soundType + " sound"
}

// Overlay manager for multiple indicators
Rectangle {
    id: accessibilityOverlay
    anchors.fill: parent
    color: "transparent"
    z: 999
    visible: false

    property var activeIndicators: []

    function showSoundVisualization(config) {
        // Create new indicator
        var indicator = Qt.createQmlObject(`
            import QtQuick
            import "../components"
            AccessibilityVisualIndicator {
                id: newIndicator
            }
        `, accessibilityOverlay)

        if (indicator) {
            indicator.showVisualization(config)
            activeIndicators.push(indicator)
            
            // Clean up when finished
            indicator.onIsActiveChanged.connect(function() {
                if (!indicator.isActive) {
                    var index = activeIndicators.indexOf(indicator)
                    if (index > -1) {
                        activeIndicators.splice(index, 1)
                    }
                    indicator.destroy(1000) // Delay destruction for fade out
                }
            })
        }
    }

    function clearAllIndicators() {
        for (var i = 0; i < activeIndicators.length; i++) {
            activeIndicators[i].stopVisualization()
        }
        activeIndicators = []
    }

    // Global accessibility settings
    property bool visualIndicatorsEnabled: true
    property bool soundCaptionsEnabled: true
    property bool highContrastMode: false
    property real indicatorOpacity: 0.9
    property real indicatorSize: 1.0

    Component.onCompleted: {
        visible = true
    }
}