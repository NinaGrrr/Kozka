import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: stronaNauki
    property var logika
    signal wrocDoMenu()

    Rectangle {
        anchors.fill: parent
        color: "#F4F4F9"
    }

    // Górny pasek z powrotem i nazwą aktualnej talii
    RowLayout {
        id: pasekGorny
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 20
        anchors.topMargin: 28

        Button {
            implicitWidth: 86
            implicitHeight: 38
            contentItem: Text {
                text: "← Talie"
                font.pixelSize: 14
                font.weight: Font.Medium
                color: "#2C3E50"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: parent.pressed ? "#DCDCE4" : "#E5E5EA"
                radius: 19
            }
            onClicked: stronaNauki.wrocDoMenu()
        }

        Text {
            text: stronaNauki.logika.aktualnaTalia
            font.family: "Segoe UI"
            font.pixelSize: 18
            font.weight: Font.DemiBold
            color: "#2C3E50"
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Item { implicitWidth: 86 } // Symetryczny odstęp, żeby tytuł był idealnie na środku
    }

    // Pasek postępu
    Rectangle {
        id: tloPaska
        width: parent.width * 0.85
        height: 12
        anchors.top: pasekGorny.bottom
        anchors.topMargin: 16
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#E5E5EA"
        radius: height / 2

        Rectangle {
            width: parent.width * stronaNauki.logika.postep
            height: parent.height
            color: "#2ECC71"
            radius: height / 2

            Behavior on width {
                NumberAnimation { duration: 400; easing.type: Easing.OutQuint }
            }
        }
    }

    // Karta 3D z kliknięciem i bez "spoilera"
    Flipable {
        id: karta
        width: parent.width * 0.85
        anchors.top: tloPaska.bottom
        anchors.bottom: panelPrzyciskow.top
        anchors.topMargin: 22
        anchors.bottomMargin: 22
        anchors.horizontalCenter: parent.horizontalCenter

        front: Rectangle {
            anchors.fill: parent
            color: "white"
            radius: 20
            border.color: "#E5E5EA"
            border.width: 2

            Text {
                anchors.centerIn: parent
                width: parent.width - 40
                wrapMode: Text.WordWrap
                font.family: "Segoe UI"
                font.pixelSize: 42
                font.weight: Font.DemiBold
                color: "#2C3E50"
                text: stronaNauki.logika.koniecNauki
                      ? "Gratulacje! xD\nKoniec na dziś."
                      : stronaNauki.logika.aktualneSlowo
                horizontalAlignment: Text.AlignHCenter
            }
        }

        back: Rectangle {
            anchors.fill: parent
            color: "white"
            radius: 20
            border.color: "#E5E5EA"
            border.width: 2

            Text {
                anchors.centerIn: parent
                width: parent.width - 40
                wrapMode: Text.WordWrap
                font.family: "Segoe UI"
                font.pixelSize: 42
                font.weight: Font.DemiBold
                color: "#2C3E50"
                text: stronaNauki.logika.aktualneTlumaczenie
                horizontalAlignment: Text.AlignHCenter
            }
        }

        transform: Rotation {
            id: osObrotu
            origin.x: karta.width / 2
            origin.y: karta.height / 2
            axis.x: 0; axis.y: 1; axis.z: 0
            angle: 0
        }

        NumberAnimation {
            id: animacjaObrotu
            target: osObrotu
            property: "angle"
            duration: 400
            easing.type: Easing.InOutQuad
        }

        Connections {
            target: stronaNauki.logika

            function onFiszkaZmieniona() {
                animacjaObrotu.stop()
                osObrotu.angle = 0
            }

            function onKoniecNaukiZmieniony() {
                if (stronaNauki.logika.koniecNauki) {
                    animacjaObrotu.stop()
                    osObrotu.angle = 0
                }
            }

            function onOdwrocenieZmienione() {
                let docelowyKat = stronaNauki.logika.czyOdwrocona ? 180 : 0
                if (osObrotu.angle !== docelowyKat) {
                    animacjaObrotu.to = docelowyKat
                    animacjaObrotu.restart()
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !stronaNauki.logika.koniecNauki
            cursorShape: Qt.PointingHandCursor
            onClicked: stronaNauki.logika.odwrocFiszke()
        }
    }

    // Panel przycisków (w trakcie nauki lub po jej zakończeniu)
    Item {
        id: panelPrzyciskow
        width: parent.width * 0.85
        height: 114
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 30

        Column {
            anchors.fill: parent
            spacing: 14
            visible: !stronaNauki.logika.koniecNauki

            Button {
                width: parent.width
                height: 50
                contentItem: Text {
                    text: "Odwróć"
                    font.pixelSize: 17
                    font.weight: Font.Medium
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: parent.pressed ? "#34495E" : "#2C3E50"
                    radius: 25
                }
                onClicked: stronaNauki.logika.odwrocFiszke()
            }

            Row {
                width: parent.width
                spacing: 14

                Button {
                    width: (parent.width - parent.spacing) / 2
                    height: 50
                    contentItem: Text {
                        text: "Nieopanowane"
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: parent.pressed ? "#C0392B" : "#E74C3C"
                        radius: 25
                    }
                    onClicked: stronaNauki.logika.nieZnamFiszki()
                }

                Button {
                    width: (parent.width - parent.spacing) / 2
                    height: 50
                    contentItem: Text {
                        text: "Opanowane"
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: parent.pressed ? "#27AE60" : "#2ECC71"
                        radius: 25
                    }
                    onClicked: stronaNauki.logika.znamFiszke()
                }
            }
        }

        Button {
            anchors.centerIn: parent
            width: parent.width
            height: 52
            visible: stronaNauki.logika.koniecNauki
            contentItem: Text {
                text: "Wróć do wyboru talii"
                font.pixelSize: 17
                font.weight: Font.Medium
                color: "white"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: parent.pressed ? "#34495E" : "#2C3E50"
                radius: 26
            }
            onClicked: stronaNauki.wrocDoMenu()
        }
    }
}