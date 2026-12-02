// Client for Speech Note's speech-to-text D-Bus service (org.mkiol.Speech).
// Speech Note (harbour-dsnote) does the recording and recognition offline.
import QtQuick 2.0
import Nemo.DBus 2.0

Item {
    id: speech

    // Speech Note's speech_mode_t: 0 automatic (until stopped), 2 single sentence
    property int mode: 0
    property string lang: ""          // "" = Speech Note's default STT model
    property int task: -1
    property int lastTask: -1
    property bool starting: false
    readonly property bool listening: task >= 0
    property string partial: ""
    property string error: ""

    signal textDecoded(string text)
    signal finished()

    function toggle() {
        if (listening || starting) stop()
        else start()
    }

    function start() {
        error = ""
        partial = ""
        starting = true
        dbus.typedCall("SttStartListen",
                       [{ "type": "i", "value": mode },
                        { "type": "s", "value": lang },
                        { "type": "s", "value": "" }],
                       function(t) {
                           starting = false
                           if (t < 0) {
                               error = "Speech Note could not start listening. Open Speech Note and "
                                     + "download a speech-to-text model"
                                     + (lang !== "" ? " for language '" + lang + "'." : ".")
                           } else {
                               task = t
                               lastTask = t
                           }
                       },
                       function(err) {
                           starting = false
                           error = "Speech Note is not installed or not responding."
                       })
    }

    function stop() {
        if (task >= 0) {
            dbus.typedCall("SttStopListen", [{ "type": "i", "value": task }])
        }
        starting = false
    }

    function cancel() {
        if (task >= 0) {
            dbus.typedCall("Cancel", [{ "type": "i", "value": task }])
        }
        _end()
    }

    function _end() {
        var was = task >= 0
        task = -1
        starting = false
        partial = ""
        if (was) finished()
    }

    DBusInterface {
        id: dbus

        bus: DBus.SessionBus
        service: "org.mkiol.Speech"
        path: "/"
        iface: "org.mkiol.Speech"
        signalsEnabled: true

        // D-Bus signal handlers (first letter lower-cased by Nemo.DBus)
        function sttIntermediateTextDecoded(text, lang, t) {
            if (t === speech.task) speech.partial = text
        }

        function sttTextDecoded(text, lang, t) {
            if (t === speech.lastTask) {
                speech.partial = ""
                if (text && text.trim() !== "") speech.textDecoded(text.trim())
            }
        }

        function currentTaskPropertyChanged(t) {
            if (speech.task >= 0 && t !== speech.task) {
                // Final text may arrive just after the task ends.
                endTimer.restart()
            }
        }
    }

    Timer {
        id: endTimer
        interval: 400
        onTriggered: speech._end()
    }

    // Speech Note drops tasks that are not kept alive (10 s timeout).
    Timer {
        interval: 4000
        repeat: true
        running: speech.task >= 0
        onTriggered: {
            dbus.typedCall("KeepAliveTask", [{ "type": "i", "value": speech.task }])
            dbus.typedCall("KeepAliveService", [])
        }
    }
}
