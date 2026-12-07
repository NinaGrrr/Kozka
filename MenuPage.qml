import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: stronaMenu
    property var logika
    signal wybranoTalie()

    Rectangle {
        anchors.fill: parent
        color: "#F4F4F9"
    }

    // Nagłówek ekranu głównego
    RowLayout {
        id: naglowek
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 24
        anchors.topMargin: 36

        Text {
            text: "Twoje talie"
            font.family: "Segoe UI"
            font.pixelSize: 28
            font.weight: Font.Bold
            color: "#2C3E50"
            Layout.fillWidth: true
        }

        Button {
            implicitWidth: 110
            implicitHeight: 42
            contentItem: Text {
                text: "+ Nowa"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: "white"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: parent.pressed ? "#27AE60" : "#2ECC71"
                radius: 21
            }
            onClicked: dialogNowejTalii.open()
        }
    }

    // Lista dostępnych talii
    ListView {
        id: listaTalii
        anchors.top: naglowek.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 24
        anchors.topMargin: 20
        spacing: 12
        clip: true

        model: stronaMenu.logika.dostepneTalie

        delegate: Rectangle {
            width: listaTalii.width
            height: 68
            color: obszarKarty.pressed ? "#EFEFF4" : "white"
            radius: 16
            border.color: "#E5E5EA"
            border.width: 2

            MouseArea {
                id: obszarKarty
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    stronaMenu.logika.otworzTalie(modelData)
                    stronaMenu.wybranoTalie()
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 12

                Text {
                    text: modelData
                    font.family: "Segoe UI"
                    font.pixelSize: 19
                    font.weight: Font.DemiBold
                    color: "#2C3E50"
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Button {
                    implicitWidth: 36
                    implicitHeight: 36
                    contentItem: Text {
                        text: "✕"
                        font.pixelSize: 16
                        color: "#95A5A6"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: parent.pressed ? "#FADBD8" : "transparent"
                        radius: 18
                    }
                    onClicked: stronaMenu.logika.usunTalie(modelData)
                }
            }
        }
    }

    // Okno dialogowe do wklejenia nowej talii JSON
    Dialog {
        id: dialogNowejTalii
        title: "Nowa talia (JSON)"
        modal: true
        anchors.centerIn: parent
        width: parent.width * 0.9
        height: parent.height * 0.72

        property string komunikatBledu: ""

        onAboutToShow: {
            poleNazwy.text = ""
            poleJson.text = ""
            komunikatBledu = ""
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            TextField {
                id: poleNazwy
                Layout.fillWidth: true
                placeholderText: "Nazwa talii (np. Jedzenie)"
                font.pixelSize: 15
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true

                TextArea {
                    id: poleJson
                    wrapMode: TextEdit.Wrap
                    font.family: "Consolas"
                    font.pixelSize: 12
                    placeholderText: "Wklej tablicę JSON z LLM-a, np.:\n[\n  {\"slowo\": \"물\", \"tlumaczenie\": \"Woda\"}\n]"
                }
            }

            Text {
                text: dialogNowejTalii.komunikatBledu
                color: "#E74C3C"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
                visible: text !== ""
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    text: "Anuluj"
                    Layout.fillWidth: true
                    onClicked: dialogNowejTalii.close()
                }

                Button {
                    text: "Zapisz"
                    Layout.fillWidth: true
                    onClicked: {
                        let blad = stronaMenu.logika.dodajTalieZJson(poleNazwy.text, poleJson.text)
                        if (blad === "") {
                            dialogNowejTalii.close()
                        } else {
                            dialogNowejTalii.komunikatBledu = blad
                        }
                    }
                }
            }
        }
    }
}