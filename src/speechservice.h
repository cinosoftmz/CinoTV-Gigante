#pragma once

#include <QObject>
#include <QProcess>
#include <QString>

// Leitura em voz alta para Windows usando uma voz SAPI masculina instalada.
class SpeechService final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)

public:
    explicit SpeechService(QObject *parent = nullptr);
    bool speaking() const;
    QString status() const;

    Q_INVOKABLE void speak(const QString &text, const QString &languageCode);
    Q_INVOKABLE void stop();

signals:
    void speakingChanged();
    void statusChanged();

private:
    void setStatus(const QString &status);
    QProcess m_process;
    QString m_status = QStringLiteral("Leitura em voz alta pronta.");
    bool m_speaking = false;
};
