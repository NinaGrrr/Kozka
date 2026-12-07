#include "flashcardmanager.h"
#include <QDebug>
#include <QRandomGenerator>
#include <QDir>
#include <QFileInfo>
#include <QJsonParseError>
#include <QRegularExpression>
#include <QStandardPaths>

FlashcardManager::FlashcardManager(QObject *parent)
    : QObject(parent), m_aktualnyIndeks(0), m_czyOdwrocona(false), m_koniecNauki(false)
{
    inicjalizujFolderTalii();
    odswiezListeTalii();
}

// --- GETTERY (QML używa ich, gdy odbierze sygnał NOTIFY) ---
QString FlashcardManager::pobierzSlowo() const { return m_aktualneSlowo; }
QString FlashcardManager::pobierzTlumaczenie() const { return m_aktualneTlumaczenie; }
bool FlashcardManager::pobierzCzyOdwrocona() const { return m_czyOdwrocona; }
bool FlashcardManager::pobierzKoniecNauki() const { return m_koniecNauki; }
QStringList FlashcardManager::pobierzDostepneTalie() const { return m_dostepneTalie; }
QString FlashcardManager::pobierzAktualnaTalie() const { return m_aktualnaTalia; }
// --- SLOTY (Reakcje na fizyczne kliknięcia w QML) ---
void FlashcardManager::odwrocFiszke()
{
    m_czyOdwrocona = !m_czyOdwrocona;
    emit odwrocenieZmienione();
}

void FlashcardManager::losujFiszke()
{
    if (m_nieprzejrzaneIndeksy.empty()) {
        m_koniecNauki = true;
        m_czyOdwrocona = false;
        emit koniecNaukiZmieniony();
        emit odwrocenieZmienione();
        emit postepZmieniony();
        return;
    }

    int wylosowanaPozycja = QRandomGenerator::global()->bounded(static_cast<int>(m_nieprzejrzaneIndeksy.size()));
    m_aktualnyIndeks = m_nieprzejrzaneIndeksy[wylosowanaPozycja];

    m_nieprzejrzaneIndeksy[wylosowanaPozycja] = m_nieprzejrzaneIndeksy.back();
    m_nieprzejrzaneIndeksy.pop_back();

    aktualizujStanDlaEkranu();
    emit postepZmieniony();
}

void FlashcardManager::znamFiszke()
{
    // Fiszka została już usunięta z wektora podczas losowania,
    // więc po prostu losujemy następną.
    losujFiszke();
}

void FlashcardManager::nieZnamFiszki()
{
    // Użytkownik nie pamięta, więc zwracamy indeks z powrotem do puli.
    m_nieprzejrzaneIndeksy.push_back(m_aktualnyIndeks);
    losujFiszke();
}

double FlashcardManager::pobierzPostep() const
{
    if (m_talia.empty()) return 0.0;
    if (m_koniecNauki) return 1.0;

    // Dodajemy +1, bo aktualnie wyświetlana fiszka jest wyrzucona z wektora
    return 1.0 - (static_cast<double>(m_nieprzejrzaneIndeksy.size() + 1) / m_talia.size());
}

// --- WEWNĘTRZNA LOGIKA ---
void FlashcardManager::aktualizujStanDlaEkranu()
{
    if (m_talia.empty()) return;

    Fiszka obecnaFiszka = m_talia[m_aktualnyIndeks];
    m_aktualneSlowo = obecnaFiszka.slowo;
    m_aktualneTlumaczenie = obecnaFiszka.tlumaczenie;

    m_czyOdwrocona = false;
    emit fiszkaZmieniona();
    emit odwrocenieZmienione();
}

void FlashcardManager::inicjalizujFolderTalii()
{
    QString baza = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    m_folderTalii = baza + "/talie";

    QDir dir(m_folderTalii);
    if (!dir.exists()) {
        dir.mkpath(".");
    }

    // Pierwsze uruchomienie: skopiuj startową talię z zasobów .qrc przez odczyt/zapis bajtów
    // (QFile::copy z :/ przenosi atrybut tylko-do-odczytu, co potrafi zablokować późniejsze usuwanie)
    if (dir.entryList({"*.json"}, QDir::Files).isEmpty()) {
        QFile zrodlo(":/fiszki.json");
        if (zrodlo.open(QIODevice::ReadOnly)) {
            QFile cel(m_folderTalii + "/Podstawy.json");
            if (cel.open(QIODevice::WriteOnly)) {
                cel.write(zrodlo.readAll());
                cel.close();
            }
            zrodlo.close();
        }
    }
}

void FlashcardManager::odswiezListeTalii()
{
    QDir dir(m_folderTalii);
    QStringList pliki = dir.entryList({"*.json"}, QDir::Files, QDir::Name);

    m_dostepneTalie.clear();
    for (const QString &plik : pliki) {
        m_dostepneTalie.append(QFileInfo(plik).completeBaseName());
    }
    emit listaTaliiZmieniona();
}

void FlashcardManager::otworzTalie(const QString &nazwaTalii)
{
    m_aktualnaTalia = nazwaTalii;
    emit aktualnaTaliaZmieniona();

    QString sciezka = m_folderTalii + "/" + nazwaTalii + ".json";
    wczytajZPliku(sciezka);
}

QString FlashcardManager::dodajTalieZJson(const QString &nazwaTalii, const QString &trescJson)
{
    // 1. Oczyszczenie nazwy pliku z niedozwolonych znaków
    QString czystaNazwa = nazwaTalii.trimmed();
    czystaNazwa.remove(QRegularExpression(R"([\\/:*?"<>|])"));
    if (czystaNazwa.isEmpty()) {
        return "Podaj nazwę talii.";
    }

    QString sciezka = m_folderTalii + "/" + czystaNazwa + ".json";
    if (QFile::exists(sciezka)) {
        return "Talia o tej nazwie już istnieje.";
    }

    // 2. Automatyczne usunięcie znaczników ```json ... ``` jeśli wkleisz blok prosto z LLM-a
    QString czystyJson = trescJson.trimmed();
    if (czystyJson.startsWith("```")) {
        int koniecPierwszejLinii = czystyJson.indexOf('\n');
        if (koniecPierwszejLinii != -1) {
            czystyJson = czystyJson.mid(koniecPierwszejLinii + 1);
        }
        if (czystyJson.endsWith("```")) {
            czystyJson.chop(3);
        }
        czystyJson = czystyJson.trimmed();
    }

    // 3. Walidacja składni i struktury JSON-a przed zapisem na dysk
    QJsonParseError bladParsowania;
    QJsonDocument doc = QJsonDocument::fromJson(czystyJson.toUtf8(), &bladParsowania);
    if (bladParsowania.error != QJsonParseError::NoError) {
        return "Błąd składni JSON: " + bladParsowania.errorString();
    }
    if (!doc.isArray() || doc.array().isEmpty()) {
        return "JSON musi być niepustą tablicą [ ... ].";
    }

    for (const QJsonValue &val : doc.array()) {
        QJsonObject obj = val.toObject();
        if (!obj.contains("slowo") || !obj.contains("tlumaczenie")) {
            return "Każda fiszka musi mieć pola \"slowo\" i \"tlumaczenie\".";
        }
    }

    // 4. Zapis sformatowanego pliku i odświeżenie listy
    QFile plik(sciezka);
    if (!plik.open(QIODevice::WriteOnly | QIODevice::Text)) {
        return "Nie udało się zapisać pliku na urządzeniu.";
    }
    plik.write(doc.toJson(QJsonDocument::Indented));
    plik.close();

    odswiezListeTalii();
    return ""; // Pusty string = sukces
}

void FlashcardManager::usunTalie(const QString &nazwaTalii)
{
    QFile::remove(m_folderTalii + "/" + nazwaTalii + ".json");
    odswiezListeTalii();
}

void FlashcardManager::wczytajZPliku(const QString &sciezka)
{
    QFile plik(sciezka);
    if (!plik.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qDebug() << "BŁĄD: Nie udało się otworzyć pliku:" << sciezka;
        return;
    }
    QByteArray dane = plik.readAll();
    plik.close();
    QJsonDocument doc = QJsonDocument::fromJson(dane);
    if (!doc.isArray()) {
        qDebug() << "BŁĄD: Plik JSON nie zawiera tablicy [] na samej górze!";
        return;
    }
    m_talia.clear();
    QJsonArray tablica = doc.array();
    for (const QJsonValue &wartosc : tablica) {
        QJsonObject obiekt = wartosc.toObject();

        Fiszka nowaFiszka;
        nowaFiszka.id = obiekt["id"].toInt();
        nowaFiszka.slowo = obiekt["slowo"].toString();
        nowaFiszka.tlumaczenie = obiekt["tlumaczenie"].toString();

        m_talia.push_back(nowaFiszka);
    }

    if (!m_talia.empty()) {
        m_koniecNauki = false;
        m_nieprzejrzaneIndeksy.clear();
        for (int i = 0; i < m_talia.size(); ++i) {
            m_nieprzejrzaneIndeksy.push_back(i);
        }
        emit koniecNaukiZmieniony();
        losujFiszke(); // Od razu losujemy pierwszą fiszkę z worka
        qDebug() << "SUKCES: Załadowano fiszek:" << m_talia.size();
    }
}

