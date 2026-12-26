#include "speechservice.h"

#include <QByteArray>
#include <QStringList>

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
            this, [this](int exitCode, QProcess::ExitStatus) {
        if (m_speaking) {
            m_speaking = false;
            emit speakingChanged();
        }
        if (exitCode == 0) {
            setStatus(QStringLiteral("Leitura concluída."));
        } else if (m_process.readAllStandardError().contains("NO_MALE_VOICE")) {
            setStatus(QStringLiteral("Não há uma voz masculina instalada para este idioma."));
        } else {
            setStatus(QStringLiteral("Não foi possível reproduzir a descrição com a voz selecionada."));
        }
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

void SpeechService::speak(const QString &text, const QString &languageCode)
{
    const QString cleanText = text.trimmed();
    if (cleanText.isEmpty()) {
        setStatus(QStringLiteral("Não há descrição para ler."));
        return;
    }
#ifdef Q_OS_WIN
    const QString cleanLanguageCode = languageCode.trimmed();
    const QStringList supportedLanguages = {
        QStringLiteral("pt-PT"), QStringLiteral("en-US"), QStringLiteral("es-ES"),
        QStringLiteral("fr-FR"), QStringLiteral("it-IT"), QStringLiteral("ja-JP"),
        QStringLiteral("zh-CN"), QStringLiteral("ru-RU"), QStringLiteral("de-DE"),
        QStringLiteral("ar-SA"), QStringLiteral("hi-IN"), QStringLiteral("ko-KR"),
        QStringLiteral("sw-KE")
    };
    if (!supportedLanguages.contains(cleanLanguageCode)) {
        setStatus(QStringLiteral("O idioma selecionado não está disponível."));
        return;
    }

    stop();
    const QByteArray textBase64 = cleanText.toUtf8().toBase64();
    const QByteArray languageBase64 = cleanLanguageCode.toUtf8().toBase64();
    const QString script = QStringLiteral(
        "$ErrorActionPreference='Stop';"
        "try{"
        "$raw=[Convert]::FromBase64String('%1');"
        "$message=[Text.Encoding]::UTF8.GetString($raw);"
        "$languageRaw=[Convert]::FromBase64String('%2');"
        "$languageCode=[Text.Encoding]::UTF8.GetString($languageRaw);"
        "$languageIds=@{'pt-PT'=@('816','416');'en-US'=@('409');'es-ES'=@('C0A','40A');'fr-FR'=@('40C');'it-IT'=@('410');'ja-JP'=@('411');'zh-CN'=@('804');'ru-RU'=@('419');'de-DE'=@('407');'ar-SA'=@('401');'hi-IN'=@('439');'ko-KR'=@('412');'sw-KE'=@('441')};"
        "$wanted=$languageIds[$languageCode];"
        "$voice=New-Object -ComObject SAPI.SpVoice;"
        "$voices=$voice.GetVoices();$selected=$null;"
        "for($i=0;$i -lt $voices.Count;$i++){"
        "$candidate=$voices.Item($i);"
        "try{$gender=$candidate.GetAttribute('Gender');$voiceLanguages=$candidate.GetAttribute('Language') -split '[,; ]';}catch{continue};"
        "if($gender -ne 'Male'){continue};"
        "foreach($id in $voiceLanguages){$normalized=($id -replace '^0+','').ToUpper();if($wanted -contains $normalized){$selected=$candidate;break}};"
        "if($null -ne $selected){break}"
        "};"
        "if($null -eq $selected){[Console]::Error.WriteLine('NO_MALE_VOICE');exit 2};"
        "$voice.Voice=$selected;$voice.Rate=0;$voice.Volume=100;"
        "$null=$voice.Speak($message);"
        "}catch{[Console]::Error.WriteLine($_.Exception.Message);exit 1}")
        .arg(QString::fromLatin1(textBase64), QString::fromLatin1(languageBase64));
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
    Q_UNUSED(languageCode)
    setStatus(QStringLiteral("A leitura em voz alta requer Windows e uma voz masculina instalada para o idioma escolhido."));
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
