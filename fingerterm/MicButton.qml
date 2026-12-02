// Microphone button for Fingerterm, loaded from Fingerterm's Main.qml by a
// small Loader that sailfish-voice-input inserts. Uses Fingerterm's ids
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
        y: vkb.y - height - 12
        width: size
        height: size
        visible: vkb.visible

        function typeText(text) {
            // Commands are usually spoken without a final full stop.
            text = text.replace(/[.。]\s*$/, "")
            if (text !== "") term.putString(text)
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

        // Live text / errors, shown to the left of the button.
        Rectangle {
            id: bubble
            property string text: speech.error !== "" ? speech.error
                                  : (speech.partial !== "" ? speech.partial
                                     : (speech.starting ? "Starting…"
                                        : (speech.listening ? "Listening…" : "")))
            visible: text !== ""
            anchors { right: parent.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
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

        Component.onDestruction: speech.cancel()
    }
}
