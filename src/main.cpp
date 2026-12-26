#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlError>
#include <QQuickStyle>
#include <QStandardPaths>
#include <QDir>
#include <QCoreApplication>
#include <QFile>
#include <QTextStream>
#include "iptvservice.h"
#include "paymentservice.h"
#include "speechservice.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("CinoTV Gigante"));
    QGuiApplication::setOrganizationName(QStringLiteral("Cinosoft"));
    QGuiApplication::setApplicationVersion(QStringLiteral("2.2.0"));

    QQuickStyle::setStyle(QStringLiteral("Basic"));

    const QString appData = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (!QDir().mkpath(appData))
        qWarning("CinoTV: não foi possível criar a pasta de dados.");
    const QString startupLogPath = appData + QStringLiteral("/startup.log");
    const auto writeStartupLog = [startupLogPath](const QString &message) {
        QFile logFile(startupLogPath);
        if (logFile.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text)) {
            QTextStream stream(&logFile);
            stream << message << '\n';
        }
    };
    writeStartupLog(QStringLiteral("CinoTV startup"));

    IPTVService iptv;
    PaymentService payments;
    SpeechService speech;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("iptvService"), &iptv);
    engine.rootContext()->setContextProperty(QStringLiteral("paymentService"), &payments);
    engine.rootContext()->setContextProperty(QStringLiteral("speechService"), &speech);

    QObject::connect(&engine, &QQmlApplicationEngine::warnings,
                     [writeStartupLog](const QList<QQmlError> &warnings) {
        for (const QQmlError &warning : warnings) {
            qWarning().noquote() << warning.toString();
            writeStartupLog(warning.toString());
        }
    });

    const QUrl mainUrl(QStringLiteral("qrc:/qt/qml/CinoTV/qml/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [mainUrl, writeStartupLog](QObject *object, const QUrl &url) {
        if (!object && url == mainUrl) {
            writeStartupLog(QStringLiteral("Main.qml object creation failed"));
            QCoreApplication::exit(-1);
        } else if (object) {
            writeStartupLog(QStringLiteral("Main.qml object created"));
        }
    }, Qt::QueuedConnection);

    engine.load(mainUrl);
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
