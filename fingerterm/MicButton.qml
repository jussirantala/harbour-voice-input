// Microphone button for Fingerterm, loaded from Fingerterm's Main.qml by a
// small Loader that harbour-voice-input inserts. Uses Fingerterm's ids
// "vkb", "term" and "window" from the loading context.
import QtQuick 2.0

Item {
    id: root
    // The Loader sizes this item to the whole Fingerterm window.

    Item {
        id: mic

        property int size: Math.round(vkb.keywidth * 1.3)

        anchors.right: parent.right
        anchors.rightMargin: vkb.horizontalMargin + 8
        // Always visible: above the keyboard when it is shown, otherwise (keyboard
        // layout "off", or the terminal has no focus) in the bottom right corner.
        y: vkb.visible ? vkb.y - height - 12
                       : parent.height - height - vkb.bottomMargin - 12
        width: size
        height: size

        function typeText(text) {
            // Commands are usually spoken without a final full stop.
            text = text.replace(/[.。]\s*$/, "")
            if (text === "") return
            term.putString(text)
            // Auto-send: press Enter after the text. It is sent a moment later, as a
            // separate keypress, so programs that treat a burst of input as a paste
            // still see it as Enter.
            if (autoSend) enterTimer.restart()
        }

        // When on, Enter is pressed after each voice input.
        property bool autoSend: false

        Timer {
            id: enterTimer
            interval: 150
            onTriggered: term.putString("\r")
        }

        SpeechClient {
            id: speech
            onTextDecoded: mic.typeText(text)
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: speech.listening ? "#c03030" : (area.pressed ? "#606060" : "#303030")
            border.color: speech.listening ? "#ff8080" : "#505050"
            border.width: 2
            opacity: 0.9

            SequentialAnimation on scale {
                running: speech.listening
                loops: Animation.Infinite
                NumberAnimation { to: 1.08; duration: 500 }
                NumberAnimation { to: 1.0; duration: 500 }
                onRunningChanged: if (!running) parent.scale = 1
            }
        }

        // Simple microphone glyph drawn with rectangles.
        Item {
            anchors.centerIn: parent
            width: parent.width * 0.5
            height: parent.height * 0.6

            Rectangle {                       // capsule
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width * 0.45
                height: parent.height * 0.6
                radius: width / 2
                color: "white"
            }
            Rectangle {                       // stand
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.72
                width: Math.max(2, parent.width * 0.08)
                height: parent.height * 0.2
                color: "white"
            }
            Rectangle {                       // base
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.9
                width: parent.width * 0.5
                height: Math.max(2, parent.width * 0.08)
                color: "white"
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            onClicked: speech.toggle()
            onPressAndHold: speech.cancel()
        }

        // Auto-send toggle, to the left of the mic: a "return" arrow. Lit when on.
        Item {
            id: sendToggle
            anchors { right: parent.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
            width: mic.size
            height: mic.size

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: mic.autoSend ? "#2a7a3a" : (sendArea.pressed ? "#606060" : "#303030")
                border.color: mic.autoSend ? "#80e090" : "#505050"
                border.width: 2
                opacity: 0.9
            }

            Canvas {
                id: arrow
                anchors.centerIn: parent
                width: parent.width * 0.5
                height: parent.height * 0.4
                onPaint: {
                    var c = getContext("2d")
                    c.reset()
                    c.strokeStyle = mic.autoSend ? "white" : "#b0b0b0"
                    c.fillStyle = c.strokeStyle
                    c.lineWidth = Math.max(2, width * 0.1)
                    c.lineCap = "round"
                    c.lineJoin = "round"
                    var w = width, h = height
                    c.beginPath()               // down from the top right, then left
                    c.moveTo(w * 0.95, 0)
                    c.lineTo(w * 0.95, h * 0.85)
                    c.lineTo(w * 0.2, h * 0.85)
                    c.stroke()
                    c.beginPath()               // arrow head pointing left
                    c.moveTo(0, h * 0.85)
                    c.lineTo(w * 0.32, h * 0.55)
                    c.lineTo(w * 0.32, h * 1.0)
                    c.closePath()
                    c.fill()
                }
                Connections {
                    target: mic
                    onAutoSendChanged: arrow.requestPaint()
                }
            }

            MouseArea {
                id: sendArea
                anchors.fill: parent
                onClicked: mic.autoSend = !mic.autoSend
            }
        }

        // Enter key, shown only when auto-send is off and the keyboard is hidden, so Enter
        // can still be pressed without the on-screen keyboard. A rounded square (a keycap),
        // to tell it apart from the round auto-send toggle.
        Item {
            id: enterButton
            visible: !mic.autoSend && !vkb.visible
            anchors { right: sendToggle.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
            width: mic.size
            height: mic.size

            Rectangle {
                anchors.fill: parent
                radius: width * 0.2
                color: enterArea.pressed ? "#606060" : "#303030"
                border.color: "#505050"
                border.width: 2
                opacity: 0.9
            }

            Canvas {
                anchors.centerIn: parent
                width: parent.width * 0.5
                height: parent.height * 0.4
                onPaint: {
                    var c = getContext("2d")
                    c.reset()
                    c.strokeStyle = "white"
                    c.fillStyle = "white"
                    c.lineWidth = Math.max(2, width * 0.1)
                    c.lineCap = "round"
                    c.lineJoin = "round"
                    var w = width, h = height
                    c.beginPath()
                    c.moveTo(w * 0.95, 0)
                    c.lineTo(w * 0.95, h * 0.85)
                    c.lineTo(w * 0.2, h * 0.85)
                    c.stroke()
                    c.beginPath()
                    c.moveTo(0, h * 0.85)
                    c.lineTo(w * 0.32, h * 0.55)
                    c.lineTo(w * 0.32, h * 1.0)
                    c.closePath()
                    c.fill()
                }
            }

            MouseArea {
                id: enterArea
                anchors.fill: parent
                onClicked: term.putString("\r")
            }
        }

        // Live text / errors, shown to the left of the buttons.
        Rectangle {
            id: bubble
            property string text: speech.error !== "" ? speech.error
                                  : (speech.partial !== "" ? speech.partial
                                     : (speech.starting ? "Starting…"
                                        : (speech.listening ? "Listening…" : "")))
            visible: text !== ""
            anchors { right: enterButton.visible ? enterButton.left : sendToggle.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
            width: Math.min(bubbleText.implicitWidth + 24, window.width * 0.7)
            height: bubbleText.height + 16
            radius: 8
            color: "#e0202020"
            border.color: "#505050"

            Text {
                id: bubbleText
                anchors.centerIn: parent
                width: Math.min(implicitWidth, window.width * 0.7 - 24)
                wrapMode: Text.Wrap
                color: speech.error !== "" ? "#ff8080" : "white"
                font.pixelSize: Math.round(mic.size * 0.3)
                text: bubble.text
            }

            Timer {
                running: speech.error !== ""
                interval: 5000
                onTriggered: speech.error = ""
            }
        }

        // Never listen in the background: stop and discard when Fingerterm is no longer
        // the active app (home screen, another app, screen off).
        Connections {
            target: Qt.application
            onStateChanged: if (Qt.application.state !== Qt.ApplicationActive) speech.cancel()
        }

        Component.onDestruction: speech.cancel()
    }
}
