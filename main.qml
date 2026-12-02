import QtQuick
import QtQuick.Controls

Window {
    id: app
    width: Qt.platform.os === 'android' ? 640 : 608
    height: Qt.platform.os === 'android' ? 480 : 1080
    visible: true
    title: "Runik TTS"
    color: 'black'

    property bool appRotated: Qt.platform.os === 'android' ? Screen.width > Screen.height : Screen.width < Screen.height
    property int fs: !appRotated ? width * 0.05 : height * 0.05

    // El motor de voz se crea en tiempo de ejecución: si Runik todavía no
    // trae el módulo Qt TextToSpeech, la app igual abre y avisa del problema.
    property var tts: null
    property bool hablando: tts !== null && tts.state === 1   // 1 = TextToSpeech.Speaking
    property string estado: ''
    property string pendiente: ''   // texto a decir apenas el motor esté listo

    Component.onCompleted: crearTts()

    function crearTts() {
        try {
            tts = Qt.createQmlObject(
                'import QtTextToSpeech; TextToSpeech { }', app, 'tts')
            try { tts.locale = Qt.locale('es_AR') } catch (e) { }
            tts.stateChanged.connect(function () {
                if (tts.state === 3) {   // 3 = TextToSpeech.Error
                    app.estado = 'Error: ' + tts.errorString()
                } else if (tts.state === 0 && app.pendiente !== '') {   // 0 = Ready
                    let t = app.pendiente
                    app.pendiente = ''
                    tts.say(t)
                }
            })
            estado = 'Listo. Motor: ' + tts.engine
        } catch (e) {
            tts = null
            estado = 'Falta el módulo Qt TextToSpeech en Runik.'
            console.log('runik-tts: ' + e)
        }
    }

    function hablar() {
        if (tts === null) {
            crearTts()
            if (tts === null) return
        }
        if (hablando) {
            tts.stop()
            return
        }
        let t = txt.text.trim()
        if (t === '') {
            estado = 'Escribí algo primero.'
            return
        }
        if (tts.state === 0) {
            estado = ''
            tts.say(t)
        } else if (tts.state === 3) {
            estado = 'Error: ' + tts.errorString()
        } else {
            pendiente = t
            estado = 'Esperando el motor de voz...'
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: app.fs * 0.5
        spacing: app.fs * 0.5

        Text {
            text: 'Runik TTS'
            color: 'white'
            font.pixelSize: app.fs * 1.2
            font.bold: true
            Accessible.role: Accessible.Heading
            Accessible.name: text
        }

        Rectangle {
            width: parent.width
            height: parent.height - y - btnHablar.height - txtEstado.height - parent.spacing * 2
            color: 'black'
            border.color: 'white'
            border.width: 3
            radius: app.fs * 0.2

            ScrollView {
                id: sv
                anchors.fill: parent
                anchors.margins: app.fs * 0.3
                clip: true

                TextArea {
                    id: txt
                    wrapMode: TextArea.Wrap
                    color: 'white'
                    font.pixelSize: app.fs
                    font.bold: true
                    placeholderText: 'Escribí aquí el texto...'
                    placeholderTextColor: '#aaaaaa'
                    background: Item { }
                    Accessible.name: 'Texto para hablar'
                }
            }
        }

        Button {
            id: btnHablar
            width: parent.width
            height: app.fs * 2.4
            Accessible.name: text
            text: app.hablando ? 'Detener' : 'Hablar'
            onClicked: app.hablar()
            contentItem: Text {
                text: btnHablar.text
                color: 'white'
                font.pixelSize: app.fs * 1.2
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: btnHablar.pressed ? '#333333' : 'black'
                border.color: 'white'
                border.width: 4
                radius: app.fs * 0.3
            }
        }

        Text {
            id: txtEstado
            width: parent.width
            text: app.estado
            color: 'white'
            font.pixelSize: app.fs * 0.7
            font.bold: true
            wrapMode: Text.WordWrap
            Accessible.name: text
        }
    }
}
