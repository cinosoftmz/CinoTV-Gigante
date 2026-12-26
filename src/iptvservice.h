#pragma once

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QHash>
#include <QJsonArray>
#include <QStringList>
#include <QVector>

#include "channelmodel.h"

class IPTVService final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(ChannelModel* channels READ channels CONSTANT)
    Q_PROPERTY(bool loading READ loading NOTIFY loadingChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(QString lastUpdated READ lastUpdated NOTIFY lastUpdatedChanged)
    Q_PROPERTY(int totalChannels READ totalChannels NOTIFY totalChannelsChanged)
    Q_PROPERTY(int portugueseChannels READ portugueseChannels NOTIFY portugueseChannelsChanged)
    Q_PROPERTY(int guideSources READ guideSources NOTIFY guideSourcesChanged)
    Q_PROPERTY(QStringList countries READ countries NOTIFY countriesChanged)
    Q_PROPERTY(QStringList categories READ categories NOTIFY categoriesChanged)
    Q_PROPERTY(QStringList languages READ languages NOTIFY languagesChanged)

public:
    explicit IPTVService(QObject *parent = nullptr);

    ChannelModel *channels();
    bool loading() const;
    QString status() const;
    QString lastUpdated() const;
    int totalChannels() const;
    int portugueseChannels() const;
    int guideSources() const;
    QStringList countries() const;
    QStringList categories() const;
    QStringList languages() const;

    Q_INVOKABLE void refresh();
    Q_INVOKABLE void setSearch(const QString &text);
    Q_INVOKABLE void setCountry(const QString &country);
    Q_INVOKABLE void setCategory(const QString &category);
    Q_INVOKABLE void setLanguage(const QString &language);
    Q_INVOKABLE QVariantMap getChannel(int row) const;

signals:
    void loadingChanged();
    void statusChanged();
    void lastUpdatedChanged();
    void totalChannelsChanged();
    void portugueseChannelsChanged();
    void guideSourcesChanged();
    void countriesChanged();
    void categoriesChanged();
    void languagesChanged();
    void catalogReady();

private:
    void requestJson(const QString &key, const QUrl &url);
    void handleReply(const QString &key, QNetworkReply *reply);
    void buildCatalog();
    void loadCache();
    void saveCache(const QVector<Channel> &channels);
    void setStatus(const QString &message);
    static QString countryNameFromCode(const QString &code);
    static int qualityScore(const QString &quality);

    QNetworkAccessManager m_network;
    ChannelModel m_model;
    QHash<QString, QJsonArray> m_payloads;
    QStringList m_countries;
    QStringList m_categories;
    QStringList m_languages;
    QHash<QString, QString> m_languageNames;
    QStringList m_errors;
    int m_pending = 0;
    bool m_loading = false;
    bool m_refreshInProgress = false;
    QString m_status = QStringLiteral("Pronto para começar");
    QString m_lastUpdated = QStringLiteral("Ainda não atualizado");
    int m_total = 0;
    int m_portuguese = 0;
    int m_guideSources = 0;
};
