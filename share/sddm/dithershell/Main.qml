// dithershell login screen: the lock screen's framed box, plus user, session and power.
// Colours and wallpaper come from theme.conf / theme.conf.user (dithershell-sddm sync).
import QtQuick
import QtQml

Rectangle {
    id: root
    width: 1920
    height: 1080

    readonly property color bg: config.bg || "#1b2230"
    readonly property color fg: config.fg || "#d8ceb3"
    readonly property color fail: config.fail || "#8c897f"
    readonly property string fontName: "Terminess Nerd Font"
    readonly property bool clock12: config.clock === "12h"

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property bool failed: false
    property bool busy: false
    property real reveal: 0

    color: bg

    // model rows as plain lists (the models are C++ list models)
    Instantiator {
        id: sessions
        model: sessionModel
        delegate: QtObject { readonly property string name: model.name }
    }
    Instantiator {
        id: users
        model: userModel
        delegate: QtObject { readonly property string name: model.name }
    }
    function sessionName() {
        var s = sessions.count > 0 ? sessions.objectAt(sessionIndex) : null
        return s ? s.name : ""
    }
    function cycleSession(step) {
        if (sessions.count > 0)
            sessionIndex = (sessionIndex + step + sessions.count) % sessions.count
    }
    function cycleUser(step) {
        if (users.count === 0) return
        userIndex = (userIndex + step + users.count) % users.count
        userInput.text = users.objectAt(userIndex).name
    }
    function login() {
        if (busy || userInput.text === "") return
        failed = false
        busy = true
        busyTimeout.restart()
        sddm.login(userInput.text, passwordInput.text, sessionIndex)
    }

    // no answer from the daemon (sddm-greeter --test-mode has none): let Enter work again
    Timer {
        id: busyTimeout
        interval: 8000
        onTriggered: root.busy = false
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            busyTimeout.stop()
            root.busy = false
            root.failed = true
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
    }

    Component.onCompleted: (userInput.text === "" ? userInput : passwordInput).forceActiveFocus()

    NumberAnimation on reveal { from: 0; to: 1; duration: 600; running: true }

    Item {
        id: scene
        anchors.fill: parent

        // dither fade-in; the software renderer has no shaders, so it just appears
        layer.enabled: root.reveal < 1 && root.GraphicsInfo.api !== GraphicsInfo.Software
        layer.effect: ShaderEffect {
            property real progress: root.reveal
            property real cell: 3.0
            fragmentShader: Qt.resolvedUrl("dither.frag.qsb")
        }

        Image {
            anchors.fill: parent
            source: config.background ? (config.background.charAt(0) === "/"
                ? "file://" + config.background : Qt.resolvedUrl(config.background)) : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: false
            cache: false
        }

        // framed box in the middle, like a window: thick outer ring, thin inner ring
        Rectangle {
            id: box
            anchors.centerIn: parent
            width: 460
            height: 290
            color: root.bg
            border.color: root.fg
            border.width: 6

            Rectangle {
                anchors.fill: parent
                anchors.margins: 13
                color: "transparent"
                border.color: root.fg
                border.width: 2
            }

            Column {
                anchors.centerIn: parent
                spacing: 0

                Text {
                    id: clock
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.fg
                    font.family: root.fontName
                    font.bold: true
                    font.pixelSize: 64
                    renderType: Text.NativeRendering
                }
                Text {
                    id: date
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.fg
                    font.family: root.fontName
                    font.pixelSize: 19
                    renderType: Text.NativeRendering
                }
                Item { width: 1; height: 18 }

                Field {
                    id: userField
                    anchors.horizontalCenter: parent.horizontalCenter
                    TextInput {
                        id: userInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        horizontalAlignment: TextInput.AlignHCenter
                        color: root.fg
                        selectionColor: root.fg
                        selectedTextColor: root.bg
                        font.family: root.fontName
                        font.pixelSize: 19
                        clip: true
                        text: userModel.lastUser
                        KeyNavigation.tab: passwordInput
                        Keys.onReturnPressed: passwordInput.forceActiveFocus()
                        Keys.onEnterPressed: passwordInput.forceActiveFocus()
                        Keys.onUpPressed: root.cycleUser(-1)
                        Keys.onDownPressed: root.cycleUser(1)
                        onTextChanged: root.failed = false
                    }
                    placeholder: userInput.text === "" ? "user" : ""
                }
                Item { width: 1; height: 10 }

                Field {
                    id: passwordField
                    anchors.horizontalCenter: parent.horizontalCenter
                    ring: root.failed ? root.fail : root.fg
                    TextInput {
                        id: passwordInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        horizontalAlignment: TextInput.AlignHCenter
                        color: root.fg
                        font.family: root.fontName
                        font.pixelSize: 19
                        echoMode: TextInput.Password
                        passwordCharacter: "■"
                        passwordMaskDelay: 0
                        opacity: root.busy ? 0 : 1
                        clip: true
                        KeyNavigation.backtab: userInput
                        KeyNavigation.tab: userInput
                        Keys.onReturnPressed: root.login()
                        Keys.onEnterPressed: root.login()
                        Keys.onEscapePressed: text = ""
                        onTextChanged: if (text !== "") root.failed = false
                    }
                    placeholder: root.busy ? "logging in"
                        : passwordInput.text !== "" ? ""
                        : root.failed ? "wrong password"
                        : keyboard.capsLock ? "password (caps lock)"
                        : "password"
                    placeholderColor: root.failed ? root.fail : root.fg
                    dim: root.failed ? 1 : 0.6
                }
            }
        }

        // session: click or scroll to change, or F1 anywhere
        Plate {
            anchors.top: box.bottom
            anchors.topMargin: 16
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            Plain { text: "‹"; onClicked: root.cycleSession(-1) }
            Plain { text: root.sessionName(); onClicked: root.cycleSession(1) }
            Plain { text: "›"; onClicked: root.cycleSession(1) }
            WheelHandler {
                onWheel: function(event) { root.cycleSession(event.angleDelta.y > 0 ? -1 : 1) }
            }
        }

        // power, bottom right
        Plate {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24
            spacing: 24
            Plain { text: "suspend"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
            Plain { text: "reboot"; visible: sddm.canReboot; onClicked: sddm.reboot() }
            Plain { text: "power off"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
        }
    }

    Shortcut { sequence: "F1"; onActivated: root.cycleSession(1) }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = new Date()
            clock.text = Qt.formatTime(now, root.clock12 ? "h:mm AP" : "HH:mm")
            date.text = Qt.formatDate(now, "ddd MMM dd")
        }
    }

    // an outlined input box (hyprlock's input-field)
    component Field: Rectangle {
        property string placeholder: ""
        property color ring: root.fg
        property color placeholderColor: root.fg
        property real dim: 0.6
        width: 340
        height: 36
        color: root.bg
        border.color: ring
        border.width: 2
        Text {
            anchors.centerIn: parent
            text: parent.placeholder
            color: parent.placeholderColor
            opacity: parent.dim
            font.family: root.fontName
            font.pixelSize: 19
            renderType: Text.NativeRendering
        }
    }

    // a framed strip sized to its contents
    component Plate: Rectangle {
        default property alias content: row.data
        property alias spacing: row.spacing
        width: row.implicitWidth + 28
        height: 36
        color: root.bg
        border.color: root.fg
        border.width: 2
        Row { id: row; anchors.centerIn: parent }
    }

    // a text button
    component Plain: Text {
        signal clicked
        color: root.fg
        font.family: root.fontName
        font.pixelSize: 19
        renderType: Text.NativeRendering
        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }
}
