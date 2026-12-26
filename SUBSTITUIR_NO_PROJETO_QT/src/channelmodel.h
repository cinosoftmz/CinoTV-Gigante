#pragma once

#include <QAbstractListModel>
#include <QSet>
#include <QString>
#include <QStringList>
#include <QVector>
#include <QVariantMap>

struct Channel
{
    QString id;
    QString name;
    QString countryCode;
    QString country;
    QString categories;
    QString language;
    QStringList languages;
    QString feedName;
    QString logoUrl;
    QString streamUrl;
    QStringList streamUrls;
    QString quality;
    QString streamLabel;
    QString referrer;
    QString userAgent;
    bool portuguese = false;
    bool guideAvailable = false;
    bool requiresHeaders = false;
};

class ChannelModel final : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int count READ count NOTIFY countChanged)

public:
    enum Role {
        ChannelIdRole = Qt::UserRole + 1,
        NameRole,
        CountryRole,
        CountryCodeRole,
        CategoriesRole,
        LanguageRole,
        LanguagesRole,
        FeedNameRole,
        LogoUrlRole,
        StreamUrlRole,
        StreamUrlsRole,
        QualityRole,
        StreamLabelRole,
        FavoriteRole,
        PortugueseRole,
        GuideAvailableRole,
        RequiresHeadersRole
    };
    Q_ENUM(Role)

    explicit ChannelModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;
    int count() const;

    void replaceChannels(const QVector<Channel> &channels);
    Q_INVOKABLE QVariantMap get(int visibleRow) const;
    Q_INVOKABLE void toggleFavorite(const QString &channelId);
    Q_INVOKABLE bool isFavorite(const QString &channelId) const;
    Q_INVOKABLE void setFavoritesOnly(bool enabled);
    Q_INVOKABLE void setSearchText(const QString &text);
    Q_INVOKABLE void setCountryFilter(const QString &country);
    Q_INVOKABLE void setCategoryFilter(const QString &category);
    Q_INVOKABLE void setLanguageFilter(const QString &language);

signals:
    void countChanged();

private:
    bool matches(const Channel &channel) const;
    void rebuild();
    int sourceIndex(int visibleRow) const;

    QVector<Channel> m_all;
    QVector<int> m_visible;
    QSet<QString> m_favorites;
    QString m_search;
    QString m_country;
    QString m_category;
    QString m_language;
    bool m_favoritesOnly = false;
};
