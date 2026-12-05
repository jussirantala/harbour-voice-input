// Microphone key for the Sailfish keyboard. Tap to start dictating, tap again
// to stop. Recognised text is typed into the focused text field.
import QtQuick 2.0
import Sailfish.Silica 1.0
import com.meego.maliitquick 1.0
import com.jolla.keyboard 1.0
import "../.."

FunctionKey {
    id: micKey

    // Wider than the comma key: a function key draws its background inset by
    // Theme.paddingMedium on both sides, which left no room around the icon.
    implicitWidth: Math.max(punctuationKeyWidth, geometry.shiftKeyWidthPortrait)
    icon.width: Theme.iconSizeSmall
    icon.height: Theme.iconSizeSmall
    icon.source: "image://theme/icon-m-mic" + (speech.listening || speech.starting
                 ? "?" + Theme.highlightColor : "")
    background.color: speech.listening ? Theme.highlightBackgroundColor
                                       : (pressed ? palette.highlightBackgroundColor
                                                  : palette.primaryColor)
    background.opacity: speech.listening ? 0.6 : (pressed ? 0.6 : 0.17)
    separator: false

    onClicked: speech.toggle()

    function commitText(text) {
        var handler = keyboard.inputHandler
        // Flush any half-typed word from the predictive handler first.
        if (handler && handler.preedit !== undefined && handler.preedit !== "") {
            MInputMethodQuick.sendCommit(handler.preedit)
            handler._reset()
        }
        var prefix = ""
        if (MInputMethodQuick.surroundingTextValid && MInputMethodQuick.cursorPosition > 0) {
            var before = MInputMethodQuick.surroundingText.charAt(MInputMethodQuick.cursorPosition - 1)
            if (before !== " " && before !== "\n") prefix = " "
        }
        MInputMethodQuick.sendCommit(prefix + text)
    }

    SpeechClient {
        id: speech
        // Layout language (EN, FI, ...) picks the Speech Note model.
        lang: typeof languageCode !== "undefined" ? languageCode.toLowerCase() : ""
        onTextDecoded: micKey.commitText(text)
        onPartialChanged: MInputMethodQuick.sendPreedit(partial)
        onFinished: MInputMethodQuick.sendPreedit("")
        // Only listen while the keyboard is on screen. Once it is gone there is no
        // text field to type into, so anything still being recognised is discarded.
        allowed: MInputMethodQuick.active
    }

    Connections {
        target: MInputMethodQuick
        onActiveChanged: if (!MInputMethodQuick.active) speech.suspend("the keyboard was closed")
    }

    // Backstop, in case the signal above is not delivered while listening.
    Timer {
        interval: 1000
        repeat: true
        running: speech.listening || speech.starting
        onTriggered: if (!MInputMethodQuick.active) speech.suspend("the keyboard was closed")
    }
    Component.onDestruction: speech.cancel()

    // Error bubble above the keyboard.
    Rectangle {
        visible: errorLabel.text !== ""
        anchors { bottom: parent.top; left: parent.left; bottomMargin: Theme.paddingSmall }
        width: Math.min(errorLabel.implicitWidth + 2 * Theme.paddingMedium, Screen.width * 0.9)
        height: errorLabel.height + 2 * Theme.paddingSmall
        radius: Theme.paddingSmall
        color: Theme.rgba("black", 0.85)
        z: 100

        Label {
            id: errorLabel
            anchors.centerIn: parent
            width: Math.min(implicitWidth, Screen.width * 0.9 - 2 * Theme.paddingMedium)
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeExtraSmall
            color: "white"
            text: speech.error
        }

        Timer {
            running: speech.error !== ""
            interval: 5000
            onTriggered: speech.error = ""
        }
    }
}
