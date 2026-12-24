// Client for Speech Note's speech-to-text D-Bus service (org.mkiol.Speech).
// Speech Note (harbour-dsnote) does the recording and recognition offline.
import QtQuick 2.0
import Nemo.DBus 2.0

Item {
    id: speech

    // Speech Note's speech_mode_t: 0 automatic (until stopped), 2 single sentence
    property int mode: 0
    property string lang: ""          // "" = Speech Note's default STT model
    property string model: ""         // model actually used (see pickModel)
    property int task: -1
    property int lastTask: -1
    property bool starting: false
    readonly property bool listening: task >= 0
    property string partial: ""
    property string error: ""
    // Set to false by the owner whenever listening must not happen (app in the
    // background, keyboard hidden). Listening stops and cannot be started.
    property bool allowed: true

    signal textDecoded(string text)
    signal finished()

    function toggle() {
        if (listening || starting) stop()
        else start()
    }

    // Pick the best installed model for "lang": a Whisper model for that
    // language (larger first), then a multilingual Whisper model, then
    // whatever Speech Note uses for the language code.
    function pickModel(lang) {
        if (lang === "") {
            try { lang = String(dbus.getProperty("DefaultSttLang") || "") } catch (e) { lang = "" }
            if (lang === "") return ""
        }
        var models
        try { models = dbus.getProperty("SttModels") } catch (e) { return lang }
        if (!models) return lang
        var sizes = ["large", "medium", "small", "base", "tiny"]
        var best = "", bestRank = 1000
        for (var id in models) {
            var m = models[id]           // [id, name, ?, lang]
            var name = String(m[1]).toLowerCase()
            var mlang = String(m[3])
            if (name.indexOf("whisper") < 0) continue
            var rank
            if (mlang === lang) rank = 0
            else if (mlang === "auto") rank = 10
            else continue
            for (var i = 0; i < sizes.length; ++i)
                if (name.indexOf(sizes[i]) >= 0) { rank += i; break }
            if (rank < bestRank) { bestRank = rank; best = String(m[0]) }
        }
        return best !== "" ? best : lang
    }

    function start() {
        if (!allowed)
            return
        error = ""
        partial = ""
        starting = true
        model = pickModel(lang)
        dbus.typedCall("SttStartListen",
                       [{ "type": "i", "value": mode },
                        { "type": "s", "value": model },
                        { "type": "s", "value": "" }],
                       function(t) {
                           if (!starting || !allowed) {
                               // stop(), cancel() or suspend() came while the request was
                               // in flight: do not open the microphone after all.
                               if (t >= 0)
                                   dbus.typedCall("Cancel", [{ "type": "i", "value": t }])
                               return
                           }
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
        // Forget the task, so text that Speech Note decodes after this point is
        // dropped instead of being typed in once the app is already in the background.
        lastTask = -1
        _end()
    }

    // Stop and discard: used when listening must not continue (the app went to the
    // background, the keyboard was closed). Unlike stop(), no text is typed in.
    function suspend(reason) {
        if (task >= 0 || starting) {
            console.log("voice-input: stopped listening (" + reason + ")")
            cancel()
        }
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

    // Backstop: even if the owner misses the signal that it went to the background,
    // never keep the microphone open while listening is not allowed.
    onAllowedChanged: if (!allowed) suspend("not allowed")

    Timer {
        interval: 1000
        repeat: true
        running: speech.task >= 0 || speech.starting
        onTriggered: if (!speech.allowed) speech.suspend("not allowed")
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
