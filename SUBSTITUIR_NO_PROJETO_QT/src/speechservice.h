#pragma once

#include <QObject>
#include <QProcess>
#include <QString>

// Leitura em voz alta para Windows usando SAPI (voz instalada no sistema).
// Não requer Qt TextToSpeech nem serviços pagos/ligação à Internet.
class SpeechService final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)

public:
    explicit SpeechService(QObject *parent = nullptr);
    bool speaking() const;
    QString status() const;

    Q_INVOKABLE void speak(const QString &text);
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
