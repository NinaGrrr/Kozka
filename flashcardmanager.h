#ifndef FLASHCARDMANAGER_H
#define FLASHCARDMANAGER_H

#include <QObject>
#include <QString>
#include <vector>
#include <QFile>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QStringList>

struct Fiszka {
    int id;
    QString slowo;
    QString tlumaczenie;
};

class FlashcardManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString aktualneSlowo READ pobierzSlowo NOTIFY fiszkaZmieniona)
    Q_PROPERTY(QString aktualneTlumaczenie READ pobierzTlumaczenie NOTIFY fiszkaZmieniona)
    Q_PROPERTY(bool czyOdwrocona READ pobierzCzyOdwrocona NOTIFY odwrocenieZmienione)
    Q_PROPERTY(bool koniecNauki READ pobierzKoniecNauki NOTIFY koniecNaukiZmieniony)
    Q_PROPERTY(double postep READ pobierzPostep NOTIFY postepZmieniony)
    Q_PROPERTY(QStringList dostepneTalie READ pobierzDostepneTalie NOTIFY listaTaliiZmieniona)
    Q_PROPERTY(QString aktualnaTalia READ pobierzAktualnaTalie NOTIFY aktualnaTaliaZmieniona)

public:
    explicit FlashcardManager(QObject *parent = nullptr);
    QString pobierzSlowo() const;
    QString pobierzTlumaczenie() const;
    bool pobierzCzyOdwrocona() const;
    bool pobierzKoniecNauki() const;
    double pobierzPostep() const;
    QStringList pobierzDostepneTalie() const;
    QString pobierzAktualnaTalie() const;
    Q_INVOKABLE QString dodajTalieZJson(const QString &nazwaTalii, const QString &trescJson);

signals:
    void fiszkaZmieniona();
    void odwrocenieZmienione();
    void koniecNaukiZmieniony();
    void postepZmieniony();
    void listaTaliiZmieniona();
    void aktualnaTaliaZmieniona();

public slots:
    void odwrocFiszke();
    void wczytajZPliku(const QString &sciezka);
    void znamFiszke();
    void nieZnamFiszki();
    void otworzTalie(const QString &nazwaTalii);
    void usunTalie(const QString &nazwaTalii);
private:
    std::vector<Fiszka> m_talia;
    int m_aktualnyIndeks;
    QString m_aktualneSlowo;
    QString m_aktualneTlumaczenie;
    bool m_czyOdwrocona;
    void aktualizujStanDlaEkranu();
    bool m_koniecNauki;
    std::vector<int> m_nieprzejrzaneIndeksy;
    void losujFiszke();
    QString m_folderTalii;
    QStringList m_dostepneTalie;
    QString m_aktualnaTalia;
    void inicjalizujFolderTalii();
    void odswiezListeTalii();
};

#endif // FLASHCARDMANAGER_H
