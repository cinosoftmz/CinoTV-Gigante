#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QStandardPaths>
#include <QDir>
#include <QCoreApplication>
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

    IPTVService iptv;
    PaymentService payments;
    SpeechService speech;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("iptvService"), &iptv);
    engine.rootContext()->setContextProperty(QStringLiteral("paymentService"), &payments);
    engine.rootContext()->setContextProperty(QStringLiteral("speechService"), &speech);

    const QUrl mainUrl(QStringLiteral("qrc:/qt/qml/CinoTV/qml/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [mainUrl](QObject *object, const QUrl &url) {
        if (!object && url == mainUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);

    engine.load(mainUrl);
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
