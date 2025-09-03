import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import "../themes"

Rectangle {
    id: voiceControl
    width: 100
    height: 100
    color: "transparent"

    // Voice Control Properties
    property bool isListening: false
    property bool isProcessing: false
    property bool isEnabled: true
    property string lastResult: ""
    property bool resultCorrect: false
    property string currentPrompt: "Say a command..."

    // Signals
    signal voiceCommandReceived(string command)
    signal listeningStarted()
    signal listeningStopped()
    signal voiceError(string error)

    // Animation properties
    property real pulseScale: 1.0
    property real rippleOpacity: 0.0
    property real glowIntensity: 0.0

    // Colors based on Elemental Genius app
    readonly property color primaryColor: "#2196F3"
    readonly property color successColor: "#4CAF50" 
    readonly property color errorColor: "#F44336"
    readonly property color disabledColor: "#9E9E9E"
    readonly property color warningColor: "#FF9800"

    // Voice button states
    function getButtonColor() {
        if (!isEnabled) return disabledColor
        if (isListening) return errorColor
        if (resultCorrect && lastResult !== "") return successColor
        return primaryColor
    }

    function getStatusIcon() {
        if (isProcessing) return "⏳"
        if (isListening) return "🎤"
        return "🎙️"
    }

    function getStatusText() {
        if (isProcessing) return "Getting ready..."
        if (isListening) return "Listening... Speak now!"
        if (lastResult !== "") {
            return resultCorrect ? "Great job! 🌟" : "Try again! 💪"
        }
        return "Tap to speak"
    }

    // Ripple effect for listening state
    Rectangle {
        id: rippleEffect
        anchors.centerIn: micButton
        width: 120
        height: 120
        radius: 60
        color: primaryColor
        opacity: rippleOpacity
        visible: isListening

        PropertyAnimation on opacity {
            id: rippleAnimation
            from: 0.7
            to: 0.0
            duration: 2000
            running: isListening
            loops: Animation.Infinite
        }

        PropertyAnimation on width {
            id: rippleScaleX
            from: 80
            to: 120
            duration: 2000
            running: isListening
            loops: Animation.Infinite
        }

        PropertyAnimation on height {
            id: rippleScaleY
            from: 80
            to: 120
            duration: 2000
            running: isListening
            loops: Animation.Infinite
        }
    }

    // Glow effect for feedback
    Rectangle {
        id: glowEffect
        anchors.centerIn: micButton
        width: 100
        height: 100
        radius: 50
        color: resultCorrect ? successColor : warningColor
        opacity: glowIntensity

        PropertyAnimation on opacity {
            id: glowAnimation
            from: 0
            to: 1
            duration: 300
            onFinished: {
                glowFadeOut.start()
            }
        }

        PropertyAnimation on opacity {
            id: glowFadeOut
            from: 1
            to: 0
            duration: 700
        }
    }

    // Main microphone button
    Rectangle {
        id: micButton
        anchors.centerIn: parent
        width: 80
        height: 80
        radius: 40
        color: getButtonColor()
        border.width: 2
        border.color: Qt.lighter(getButtonColor(), 1.2)

        // Drop shadow effect
        layer.enabled: true
        layer.effect: DropShadow {
            horizontalOffset: 0
            verticalOffset: 4
            radius: 8
            samples: 17
            color: Qt.rgba(0, 0, 0, 0.3)
        }

        // Pulse animation for listening
        PropertyAnimation on scale {
            id: pulseAnimation
            from: 1.0
            to: 1.2
            duration: 1000
            running: isListening
            loops: Animation.Infinite
            easing.type: Easing.InOutQuad
        }

        // Microphone icon
        Text {
            id: micIcon
            anchors.centerIn: parent
            text: getStatusIcon()
            font.pixelSize: 32
            color: "white"
        }

        // Click handler
        MouseArea {
            anchors.fill: parent
            enabled: isEnabled && !isProcessing
            
            onPressed: {
                if (isListening) {
                    stopListening()
                } else {
                    startListening()
                }
            }

            // Visual press feedback
            onPressedChanged: {
                if (pressed) {
                    micButton.scale = 0.95
                } else {
                    micButton.scale = 1.0
                }
            }
        }

        Behavior on scale {
            PropertyAnimation {
                duration: 100
                easing.type: Easing.OutQuart
            }
        }

        Behavior on color {
            PropertyAnimation {
                duration: 200
            }
        }
    }

    // Status text below button
    Text {
        id: statusText
        anchors.top: micButton.bottom
        anchors.topMargin: 15
        anchors.horizontalCenter: parent.horizontalCenter
        text: getStatusText()
        font.pixelSize: 14
        font.weight: Font.DemiBold
        color: theme.textColor
        horizontalAlignment: Text.AlignHCenter
        width: parent.width
        wrapMode: Text.WordWrap
    }

    // Last result display
    Rectangle {
        id: resultContainer
        anchors.top: statusText.bottom
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 20
        height: resultColumn.height + 20
        radius: 12
        color: theme.surfaceColor
        border.width: 1
        border.color: theme.borderColor
        visible: lastResult !== ""

        Column {
            id: resultColumn
            anchors.centerIn: parent
            width: parent.width - 20
            spacing: 10

            Text {
                text: "You said:"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: theme.textSecondary
            }

            Text {
                text: '"' + lastResult + '"'
                font.pixelSize: 14
                color: theme.textColor
                font.italic: true
                wrapMode: Text.WordWrap
                width: parent.width
            }
        }
    }

    // Instructions panel
    Rectangle {
        id: instructionsPanel
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 20
        height: instructionsText.height + 20
        radius: 10
        color: theme.lighterColor
        
        Text {
            id: instructionsText
            anchors.centerIn: parent
            width: parent.width - 20
            text: "💡 Click and speak clearly. Try commands like 'Open Apps', 'Go Home', or 'Show Settings'"
            font.pixelSize: 11
            color: theme.textSecondary
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            lineHeight: 1.4
        }
    }

    // Voice control functions
    function startListening() {
        if (!isEnabled || isListening || isProcessing) return
        
        console.log("Starting voice recognition...")
        isProcessing = true
        listeningStarted()

        // Simulate initialization delay
        Timer {
            interval: 500
            onTriggered: {
                isProcessing = false
                isListening = true
                // Trigger haptic feedback (if available)
                // TODO: Implement actual voice recognition
                simulateVoiceRecognition()
            }
        }
    }

    function stopListening() {
        if (!isListening) return
        
        console.log("Stopping voice recognition...")
        isListening = false
        listeningStopped()
    }

    function simulateVoiceRecognition() {
        // TODO: Replace with actual voice recognition implementation
        Timer {
            interval: 3000
            onTriggered: {
                // Simulate voice command recognition
                var commands = [
                    "open apps",
                    "go home", 
                    "show settings",
                    "open elemental genius"
                ]
                var randomCommand = commands[Math.floor(Math.random() * commands.length)]
                handleVoiceResult(randomCommand, true)
            }
        }
    }

    function handleVoiceResult(transcript, isCorrect) {
        lastResult = transcript
        resultCorrect = isCorrect
        isListening = false
        isProcessing = false

        // Visual feedback
        glowIntensity = 0
        glowAnimation.start()

        // Emit signal with command
        voiceCommandReceived(transcript)

        console.log("Voice command received:", transcript)
    }

    function handleVoiceError(errorMessage) {
        isListening = false
        isProcessing = false
        voiceError(errorMessage)
        console.error("Voice recognition error:", errorMessage)
    }

    // Reset function
    function reset() {
        lastResult = ""
        resultCorrect = false
        isListening = false
        isProcessing = false
    }
}