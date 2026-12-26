#include "speechservice.h"

#include <QByteArray>

SpeechService::SpeechService(QObject *parent) : QObject(parent)
{
    connect(&m_process, &QProcess::started, this, [this]() {
        if (!m_speaking) {
            m_speaking = true;
            emit speakingChanged();
        }
        setStatus(QStringLiteral("A ler a descrição em voz alta…"));
    });
    connect(&m_process, qOverload<int, QProcess::ExitStatus>(&QProcess::finished),
            this, [this](int, QProcess::ExitStatus) {
        if (m_speaking) {
            m_speaking = false;
            emit speakingChanged();
        }
        setStatus(QStringLiteral("Leitura concluída."));
    });
    connect(&m_process, &QProcess::errorOccurred, this, [this](QProcess::ProcessError) {
        if (m_speaking) {
            m_speaking = false;
            emit speakingChanged();
        }
        setStatus(QStringLiteral("Não foi possível iniciar a voz do Windows. Verifica se existe uma voz instalada."));
    });
}

bool SpeechService::speaking() const { return m_speaking; }
QString SpeechService::status() const { return m_status; }

void SpeechService::setStatus(const QString &status)
{
    if (m_status == status)
        return;
    m_status = status;
    emit statusChanged();
}

void SpeechService::speak(const QString &text)
{
    const QString cleanText = text.trimmed();
    if (cleanText.isEmpty()) {
        setStatus(QStringLiteral("Não há descrição para ler."));
        return;
    }
#ifdef Q_OS_WIN
    stop();
    const QByteArray textBase64 = cleanText.toUtf8().toBase64();
    const QString script = QStringLiteral(
        "$ErrorActionPreference='Stop';"
        "$raw=[Convert]::FromBase64String('%1');"
        "$message=[Text.Encoding]::UTF8.GetString($raw);"
        "$voice=New-Object -ComObject SAPI.SpVoice;"
        "$voices=$voice.GetVoices();"
        "for($i=0;$i -lt $voices.Count;$i++){"
        "$v=$voices.Item($i);$d=$v.GetDescription();"
        "if($d -match 'Portugu|Portugu[eê]s|Brazil|Portugal'){ $voice.Voice=$v; break }"
        "};"
        "$voice.Rate=0;$voice.Volume=100;"
        "$null=$voice.Speak($message);")
        .arg(QString::fromLatin1(textBase64));
    // PowerShell -EncodedCommand exige Base64 de texto UTF-16LE.
    const QByteArray utf16Script(reinterpret_cast<const char *>(script.utf16()),
                                 script.size() * static_cast<int>(sizeof(char16_t)));
    const QString encodedScript = QString::fromLatin1(utf16Script.toBase64());
    m_process.setProgram(QStringLiteral("powershell.exe"));
    m_process.setArguments({QStringLiteral("-NoProfile"), QStringLiteral("-NonInteractive"),
                            QStringLiteral("-WindowStyle"), QStringLiteral("Hidden"),
                            QStringLiteral("-EncodedCommand"), encodedScript});
    m_process.start();
    setStatus(QStringLiteral("A preparar a leitura em voz alta…"));
#else
    Q_UNUSED(cleanText)
    setStatus(QStringLiteral("A leitura em voz alta está preparada para Windows."));
#endif
}

void SpeechService::stop()
{
    if (m_process.state() != QProcess::NotRunning) {
        m_process.kill();
        m_process.waitForFinished(1000);
    }
    if (m_speaking) {
        m_speaking = false;
        emit speakingChanged();
    }
    setStatus(QStringLiteral("Leitura parada."));
}
