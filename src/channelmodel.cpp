#include "channelmodel.h"

#include <QSettings>
#include <QStringList>

ChannelModel::ChannelModel(QObject *parent)
    : QAbstractListModel(parent)
{
    QSettings settings;
    const QStringList stored = settings.value(QStringLiteral("favorites")).toStringList();
    for (const QString &id : stored)
        m_favorites.insert(id);
}

int ChannelModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_visible.size();
}

int ChannelModel::count() const
{
    return m_visible.size();
}

int ChannelModel::sourceIndex(int visibleRow) const
{
    if (visibleRow < 0 || visibleRow >= m_visible.size())
        return -1;
    return m_visible.at(visibleRow);
}

QVariant ChannelModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid())
        return {};

    const int source = sourceIndex(index.row());
    if (source < 0)
        return {};

    const Channel &c = m_all.at(source);
    switch (role) {
    case ChannelIdRole: return c.id;
    case NameRole: return c.name;
    case CountryRole: return c.country;
    case CountryCodeRole: return c.countryCode;
    case CategoriesRole: return c.categories;
    case LanguageRole: return c.language;
    case LanguagesRole: return c.languages;
    case FeedNameRole: return c.feedName;
    case LogoUrlRole: return c.logoUrl;
    case StreamUrlRole: return c.streamUrl;
    case StreamUrlsRole: return c.streamUrls;
    case QualityRole: return c.quality;
    case StreamLabelRole: return c.streamLabel;
    case FavoriteRole: return m_favorites.contains(c.id);
    case PortugueseRole: return c.portuguese;
    case GuideAvailableRole: return c.guideAvailable;
    case RequiresHeadersRole: return c.requiresHeaders;
    default: return {};
    }
}

QHash<int, QByteArray> ChannelModel::roleNames() const
{
    return {
        {ChannelIdRole, "channelId"},
        {NameRole, "name"},
        {CountryRole, "country"},
        {CountryCodeRole, "countryCode"},
        {CategoriesRole, "categories"},
        {LanguageRole, "language"},
        {LanguagesRole, "languages"},
        {FeedNameRole, "feedName"},
        {LogoUrlRole, "logoUrl"},
        {StreamUrlRole, "streamUrl"},
        {StreamUrlsRole, "streamUrls"},
        {QualityRole, "quality"},
        {StreamLabelRole, "streamLabel"},
        {FavoriteRole, "favorite"},
        {PortugueseRole, "portuguese"},
        {GuideAvailableRole, "guideAvailable"},
        {RequiresHeadersRole, "requiresHeaders"}
    };
}

bool ChannelModel::matches(const Channel &c) const
{
    if (m_favoritesOnly && !m_favorites.contains(c.id))
        return false;

    if (!m_country.isEmpty() && m_country != QStringLiteral("Todos")
        && c.country.compare(m_country, Qt::CaseInsensitive) != 0)
        return false;

    if (!m_category.isEmpty() && m_category != QStringLiteral("Todas")) {
        bool categoryMatches = false;
        const QStringList categories = c.categories.split(QStringLiteral(", "), Qt::SkipEmptyParts);
        for (const QString &category : categories) {
            if (category.compare(m_category, Qt::CaseInsensitive) == 0) {
                categoryMatches = true;
                break;
            }
        }
        if (!categoryMatches)
            return false;
    }

    if (!m_language.isEmpty() && !c.languages.contains(m_language, Qt::CaseInsensitive))
        return false;

    if (!m_search.isEmpty()) {
        const QString searchable = c.name + QLatin1Char(' ') + c.id + QLatin1Char(' ')
            + c.country + QLatin1Char(' ') + c.categories + QLatin1Char(' ')
            + c.feedName;
        if (!searchable.contains(m_search, Qt::CaseInsensitive))
            return false;
    }
    return true;
}

void ChannelModel::replaceChannels(const QVector<Channel> &channels)
{
    beginResetModel();
    m_all = channels;
    m_visible.clear();
    for (int i = 0; i < m_all.size(); ++i) {
        if (matches(m_all.at(i)))
            m_visible.push_back(i);
    }
    endResetModel();
    emit countChanged();
}

void ChannelModel::rebuild()
{
    beginResetModel();
    m_visible.clear();
    for (int i = 0; i < m_all.size(); ++i) {
        if (matches(m_all.at(i)))
            m_visible.push_back(i);
    }
    endResetModel();
    emit countChanged();
}

QVariantMap ChannelModel::get(int visibleRow) const
{
    const int source = sourceIndex(visibleRow);
    if (source < 0)
        return {};

    const Channel &c = m_all.at(source);
    return {
        {QStringLiteral("id"), c.id},
        {QStringLiteral("name"), c.name},
        {QStringLiteral("country"), c.country},
        {QStringLiteral("countryCode"), c.countryCode},
        {QStringLiteral("categories"), c.categories},
        {QStringLiteral("language"), c.language},
        {QStringLiteral("languages"), c.languages},
        {QStringLiteral("feedName"), c.feedName},
        {QStringLiteral("logoUrl"), c.logoUrl},
        {QStringLiteral("streamUrl"), c.streamUrl},
        {QStringLiteral("streamUrls"), c.streamUrls},
        {QStringLiteral("quality"), c.quality},
        {QStringLiteral("streamLabel"), c.streamLabel},
        {QStringLiteral("favorite"), m_favorites.contains(c.id)},
        {QStringLiteral("requiresHeaders"), c.requiresHeaders}
    };
}

void ChannelModel::toggleFavorite(const QString &channelId)
{
    if (channelId.isEmpty())
        return;

    if (m_favorites.contains(channelId))
        m_favorites.remove(channelId);
    else
        m_favorites.insert(channelId);

    QSettings settings;
    QStringList storedFavorites;
    storedFavorites.reserve(m_favorites.size());
    for (const QString &favoriteId : m_favorites)
        storedFavorites.push_back(favoriteId);
    settings.setValue(QStringLiteral("favorites"), storedFavorites);
    rebuild();
}

bool ChannelModel::isFavorite(const QString &channelId) const
{
    return m_favorites.contains(channelId);
}

void ChannelModel::setFavoritesOnly(bool enabled)
{
    if (m_favoritesOnly == enabled)
        return;
    m_favoritesOnly = enabled;
    rebuild();
}

void ChannelModel::setSearchText(const QString &text)
{
    const QString normalized = text.trimmed();
    if (m_search == normalized)
        return;
    m_search = normalized;
    rebuild();
}

void ChannelModel::setCountryFilter(const QString &country)
{
    if (m_country == country)
        return;
    m_country = country;
    rebuild();
}

void ChannelModel::setCategoryFilter(const QString &category)
{
    if (m_category == category)
        return;
    m_category = category;
    rebuild();
}

void ChannelModel::setLanguageFilter(const QString &language)
{
    const QString normalized = language.trimmed();
    if (m_language == normalized)
        return;
    m_language = normalized;
    rebuild();
}
