import QtQuick
import QtQuick.Controls
import QtQuick.Window
import Fiszki 1.0 // Importujemy naszą wtyczkę z C++!

Window {
    width: 400
    height: 300
    visible: true
    title: "Kózka"
    color: "#F4F4F9"

    FlashcardManager {
        id: logika
    }

    Rectangle {
        id: tloPaska
        width: parent.width * 0.85
        height: 12
        anchors.top: parent.top
        anchors.topMargin: 50
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#E5E5EA"
        radius: height / 2

        Rectangle {
            id: wypelnieniePaska
            width: parent.width * logika.postep
            height: parent.height
            color: "#2ECC71"
            radius: height / 2

            Behavior on width {
                NumberAnimation {
                    duration: 400
                    easing.type: Easing.OutQuint
                }
            }
        }
    }

    Flipable {
            id: karta
            width: parent.width * 0.85
            anchors.top: tloPaska.bottom
            anchors.bottom: panelPrzyciskow.top
            anchors.topMargin: 25
            anchors.bottomMargin: 25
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
                    text: logika.koniecNauki ? "Gratulacje! xD\nKoniec na dziś." : logika.aktualneSlowo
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
                    text: logika.aktualneTlumaczenie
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

            // Jawna animacja zamiast automatycznego Behavior
            NumberAnimation {
                id: animacjaObrotu
                target: osObrotu
                property: "angle"
                duration: 400
                easing.type: Easing.InOutQuad
            }

            // Rozdzielenie zdarzenia "nowa karta" od zdarzenia "obrót karty"
            Connections {
                target: logika

                function onFiszkaZmieniona() {
                    animacjaObrotu.stop()
                    osObrotu.angle = 0
                }

                function onKoniecNaukiZmieniony() {
                    if (logika.koniecNauki) {
                        animacjaObrotu.stop()
                        osObrotu.angle = 0
                    }
                }

                function onOdwrocenieZmienione() {
                    let docelowyKat = logika.czyOdwrocona ? 180 : 0
                    if (osObrotu.angle !== docelowyKat) {
                        animacjaObrotu.to = docelowyKat
                        animacjaObrotu.restart()
                    }
                }
            }
            MouseArea {
                        anchors.fill: parent
                        enabled: !logika.koniecNauki
                        cursorShape: Qt.PointingHandCursor
                        onClicked: logika.odwrocFiszke()
                    }
        }

        // Dwurzędowy panel przycisków widoczny po obu stronach karty
        Column {
            id: panelPrzyciskow
            width: parent.width * 0.85
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 30
            spacing: 14
            visible: !logika.koniecNauki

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
                onClicked: logika.odwrocFiszke()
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
                    onClicked: logika.nieZnamFiszki()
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
                    onClicked: logika.znamFiszke()
                }
            }
        }
}