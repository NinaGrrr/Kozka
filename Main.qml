import QtQuick
import QtQuick.Controls
import QtQuick.Window
import Fiszki 1.0

Window {
    width: 400
    height: 600
    visible: true
    title: "Kozka"
    color: "#F4F4F9"

    FlashcardManager {
        id: managerFiszek
    }

    StackView {
        id: nawigacja
        anchors.fill: parent
        initialItem: widokMenu
    }

    Component {
        id: widokMenu
        MenuPage {
            logika: managerFiszek
            onWybranoTalie: nawigacja.push(widokNauki)
        }
    }

    Component {
        id: widokNauki
        StudyPage {
            logika: managerFiszek
            onWrocDoMenu: nawigacja.pop()
        }
    }

    // Obsługa systemowego przycisku "Wstecz" na Androidzie
    onClosing: function(close) {
        if (nawigacja.depth > 1) {
            close.accepted = false
            nawigacja.pop()
        }
    }
}