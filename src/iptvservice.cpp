#include "iptvservice.h"

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QNetworkRequest>
#include <QSaveFile>
#include <QStandardPaths>
#include <QUrl>
#include <algorithm>

namespace {
const QString ApiBase = QStringLiteral("https://iptv-org.github.io/api/");
const QString CacheFileName = QStringLiteral("catalog-cache.json");

QString appDataFile(const QString &name)
{
    const QString dir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(dir);
    return dir + QLatin1Char('/') + name;
}

QStringList jsonStringArray(const QJsonValue &value)
{
    QStringList result;
    for (const QJsonValue &item : value.toArray()) {
        const QString text = item.toString().trimmed();
        if (!text.isEmpty())
            result.push_back(text);
    }
    return result;
}

QString streamLabels(const QJsonObject &stream)
{
    QStringList labels;
    const QJsonValue singular = stream.value(QStringLiteral("label"));
    if (singular.isString() && !singular.toString().trimmed().isEmpty())
        labels.push_back(singular.toString().trimmed());
    labels.append(jsonStringArray(stream.value(QStringLiteral("labels"))));
    labels.removeDuplicates();
    return labels.join(QStringLiteral(" · "));
}

QString languageNameForCode(const QString &code)
{
    static const QHash<QString, QString> names = {
        {QStringLiteral("por"), QStringLiteral("Português")},
        {QStringLiteral("eng"), QStringLiteral("English")},
        {QStringLiteral("spa"), QStringLiteral("Español")},
        {QStringLiteral("fra"), QStringLiteral("Français")},
        {QStringLiteral("fre"), QStringLiteral("Français")},
        {QStringLiteral("deu"), QStringLiteral("Deutsch")},
        {QStringLiteral("ger"), QStringLiteral("Deutsch")},
        {QStringLiteral("ita"), QStringLiteral("Italiano")},
        {QStringLiteral("rus"), QStringLiteral("Русский")},
        {QStringLiteral("ara"), QStringLiteral("العربية")},
        {QStringLiteral("hin"), QStringLiteral("हिन्दी")},
        {QStringLiteral("zho"), QStringLiteral("中文")},
        {QStringLiteral("chi"), QStringLiteral("中文")},
        {QStringLiteral("ron"), QStringLiteral("Română")},
        {QStringLiteral("rum"), QStringLiteral("Română")},
        {QStringLiteral("fas"), QStringLiteral("فارسی")},
        {QStringLiteral("per"), QStringLiteral("فارسی")},
        {QStringLiteral("nld"), QStringLiteral("Nederlands")},
        {QStringLiteral("dut"), QStringLiteral("Nederlands")},
        {QStringLiteral("tur"), QStringLiteral("Türkçe")},
        {QStringLiteral("hun"), QStringLiteral("Magyar")},
        {QStringLiteral("ind"), QStringLiteral("Bahasa Indonesia")},
        {QStringLiteral("ukr"), QStringLiteral("Українська")},
        {QStringLiteral("vie"), QStringLiteral("Tiếng Việt")},
        {QStringLiteral("pol"), QStringLiteral("Polski")},
        {QStringLiteral("tam"), QStringLiteral("தமிழ்")},
        {QStringLiteral("ell"), QStringLiteral("Ελληνικά")},
        {QStringLiteral("gre"), QStringLiteral("Ελληνικά")},
        {QStringLiteral("ben"), QStringLiteral("বাংলা")},
        {QStringLiteral("mal"), QStringLiteral("മലയാളം")},
        {QStringLiteral("kor"), QStringLiteral("한국어")},
        {QStringLiteral("jpn"), QStringLiteral("日本語")},
        {QStringLiteral("pus"), QStringLiteral("پښتو")},
        {QStringLiteral("urd"), QStringLiteral("اردو")},
        {QStringLiteral("swa"), QStringLiteral("Kiswahili")},
        {QStringLiteral("swe"), QStringLiteral("Svenska")},
        {QStringLiteral("fin"), QStringLiteral("Suomi")},
        {QStringLiteral("nor"), QStringLiteral("Norsk")},
        {QStringLiteral("heb"), QStringLiteral("עברית")},
        {QStringLiteral("tha"), QStringLiteral("ไทย")}
    };
    return names.value(code.toLower(), code.toUpper());
}

bool hasLanguage(const Channel &channel, const QStringList &names)
{
    for (const QString &language : channel.languages) {
        for (const QString &name : names) {
            if (language.compare(name, Qt::CaseInsensitive) == 0)
                return true;
        }
    }
    return false;
}

int languagePriority(const Channel &channel)
{
    if (channel.portuguese || hasLanguage(channel, {QStringLiteral("Português"),
                                                    QStringLiteral("Portuguese")}))
        return 0;
    if (hasLanguage(channel, {QStringLiteral("Español"), QStringLiteral("Spanish")}))
        return 1;
    if (hasLanguage(channel, {QStringLiteral("English")}))
        return 2;
    if (hasLanguage(channel, {QStringLiteral("Français"), QStringLiteral("French")}))
        return 3;
    return 4;
}

int portugueseCountryPriority(const QString &countryCode)
{
    static const QStringList preferredCountries = {
        QStringLiteral("MZ"), QStringLiteral("BR"), QStringLiteral("PT"),
        QStringLiteral("AO"), QStringLiteral("CV")
    };
    const int index = preferredCountries.indexOf(countryCode.toUpper());
    return index < 0 ? preferredCountries.size() : index;
}

QString otherLanguageSortKey(const Channel &channel)
{
    QStringList languages = channel.languages;
    std::sort(languages.begin(), languages.end(), [](const QString &a, const QString &b) {
        return QString::localeAwareCompare(a, b) < 0;
    });
    return languages.isEmpty() ? QString() : languages.first();
}

int mozambiqueChannelPriority(const Channel &channel)
{
    if (channel.countryCode.compare(QStringLiteral("MZ"), Qt::CaseInsensitive) != 0)
        return 1;

    const QString name = channel.name.trimmed();
    if (name.startsWith(QStringLiteral("Reino Infantil"), Qt::CaseInsensitive))
        return 0;
    if (name.startsWith(QStringLiteral("EcoTV"), Qt::CaseInsensitive)
        || name.startsWith(QStringLiteral("Eco TV"), Qt::CaseInsensitive))
        return 2;
    return 1;
}

void sortChannels(QVector<Channel> &channels)
{
    std::sort(channels.begin(), channels.end(), [](const Channel &a, const Channel &b) {
        const bool mozambiqueA = a.countryCode.compare(QStringLiteral("MZ"), Qt::CaseInsensitive) == 0;
        const bool mozambiqueB = b.countryCode.compare(QStringLiteral("MZ"), Qt::CaseInsensitive) == 0;
        if (mozambiqueA != mozambiqueB)
            return mozambiqueA;
        if (mozambiqueA) {
            const int channelOrderA = mozambiqueChannelPriority(a);
            const int channelOrderB = mozambiqueChannelPriority(b);
            if (channelOrderA != channelOrderB)
                return channelOrderA < channelOrderB;
        }

        const int languageOrderA = languagePriority(a);
        const int languageOrderB = languagePriority(b);
        if (languageOrderA != languageOrderB)
            return languageOrderA < languageOrderB;

        if (languageOrderA == 0) {
            const int countryPriorityA = portugueseCountryPriority(a.countryCode);
            const int countryPriorityB = portugueseCountryPriority(b.countryCode);
            if (countryPriorityA != countryPriorityB)
                return countryPriorityA < countryPriorityB;
        } else if (languageOrderA == 4) {
            const int languageNameOrder = QString::localeAwareCompare(
                otherLanguageSortKey(a), otherLanguageSortKey(b));
            if (languageNameOrder != 0)
                return languageNameOrder < 0;
        }

        const int countryOrder = QString::localeAwareCompare(a.country, b.country);
        if (countryOrder != 0)
            return countryOrder < 0;
        return QString::localeAwareCompare(a.name, b.name) < 0;
    });
}
}

IPTVService::IPTVService(QObject *parent)
    : QObject(parent)
{
    loadCache();
}

ChannelModel *IPTVService::channels() { return &m_model; }
bool IPTVService::loading() const { return m_loading; }
QString IPTVService::status() const { return m_status; }
QString IPTVService::lastUpdated() const { return m_lastUpdated; }
int IPTVService::totalChannels() const { return m_total; }
int IPTVService::portugueseChannels() const { return m_portuguese; }
int IPTVService::guideSources() const { return m_guideSources; }
QStringList IPTVService::countries() const { return m_countries; }
QStringList IPTVService::categories() const { return m_categories; }
QStringList IPTVService::languages() const { return m_languages; }

void IPTVService::setStatus(const QString &message)
{
    if (m_status == message)
        return;
    m_status = message;
    emit statusChanged();
}

void IPTVService::refresh()
{
    if (m_refreshInProgress)
        return;

    m_refreshInProgress = true;
    m_loading = true;
    emit loadingChanged();
    m_errors.clear();
    m_payloads.clear();
    setStatus(QStringLiteral("A carregar os canais…"));

    const QHash<QString, QString> endpoints = {
        {QStringLiteral("channels"), QStringLiteral("channels.json")},
        {QStringLiteral("feeds"), QStringLiteral("feeds.json")},
        {QStringLiteral("streams"), QStringLiteral("streams.json")},
        {QStringLiteral("logos"), QStringLiteral("logos.json")},
        {QStringLiteral("guides"), QStringLiteral("guides.json")},
        {QStringLiteral("countries"), QStringLiteral("countries.json")},
        {QStringLiteral("categories"), QStringLiteral("categories.json")},
        {QStringLiteral("languages"), QStringLiteral("languages.json")}
    };

    m_pending = endpoints.size();
    for (auto it = endpoints.cbegin(); it != endpoints.cend(); ++it)
        requestJson(it.key(), QUrl(ApiBase + it.value()));
}

void IPTVService::requestJson(const QString &key, const QUrl &url)
{
    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::UserAgentHeader,
                      QStringLiteral("CinoTV-Gigante/2.1 (Cinosoft Qt IPTV client)"));
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute,
                         QNetworkRequest::NoLessSafeRedirectPolicy);
    request.setTransferTimeout(15000);

    QNetworkReply *reply = m_network.get(request);
    connect(reply, &QNetworkReply::finished, this, [this, key, reply]() {
        handleReply(key, reply);
    });
}

void IPTVService::handleReply(const QString &key, QNetworkReply *reply)
{
    const QByteArray body = reply->readAll();
    const QNetworkReply::NetworkError networkError = reply->error();
    const QString errorText = reply->errorString();
    reply->deleteLater();

    if (networkError == QNetworkReply::NoError) {
        QJsonParseError parseError;
        const QJsonDocument document = QJsonDocument::fromJson(body, &parseError);
        if (parseError.error == QJsonParseError::NoError && document.isArray()) {
            m_payloads.insert(key, document.array());
        } else {
            m_errors.push_back(key + QStringLiteral(": resposta JSON inválida"));
        }
    } else {
        m_errors.push_back(key + QStringLiteral(": ") + errorText);
    }

    --m_pending;
    const bool coreAvailable = m_payloads.contains(QStringLiteral("channels"))
        && m_payloads.contains(QStringLiteral("streams"))
        && m_payloads.contains(QStringLiteral("feeds"));

    if (coreAvailable) {
        buildCatalog();
    }

    if (m_pending > 0)
        return;

    m_loading = false;
    emit loadingChanged();
    m_refreshInProgress = false;
    if (!coreAvailable && m_model.count() > 0) {
        setStatus(QStringLiteral("A usar os canais guardados. Não foi possível atualizar agora."));
    } else if (!coreAvailable) {
        setStatus(QStringLiteral("Não foi possível carregar os canais. Verifica a ligação à Internet."));
    } else if (!m_errors.isEmpty()) {
        setStatus(QStringLiteral("%1 canais disponíveis. Alguns dados não foram atualizados.")
                  .arg(m_total));
    }
}

int IPTVService::qualityScore(const QString &quality)
{
    const QString q = quality.toLower();
    if (q.contains(QStringLiteral("2160")) || q.contains(QStringLiteral("4k"))) return 2160;
    if (q.contains(QStringLiteral("1440"))) return 1440;
    if (q.contains(QStringLiteral("1080"))) return 1080;
    if (q.contains(QStringLiteral("720"))) return 720;
    if (q.contains(QStringLiteral("576"))) return 576;
    if (q.contains(QStringLiteral("480"))) return 480;
    if (q.contains(QStringLiteral("360"))) return 360;
    return 0;
}

QString IPTVService::countryNameFromCode(const QString &code)
{
    static const QHash<QString, QString> names = {
        {QStringLiteral("MZ"), QStringLiteral("Moçambique")},
        {QStringLiteral("AO"), QStringLiteral("Angola")},
        {QStringLiteral("BR"), QStringLiteral("Brasil")},
        {QStringLiteral("PT"), QStringLiteral("Portugal")},
        {QStringLiteral("CV"), QStringLiteral("Cabo Verde")},
        {QStringLiteral("GW"), QStringLiteral("Guiné-Bissau")},
        {QStringLiteral("ST"), QStringLiteral("São Tomé e Príncipe")},
        {QStringLiteral("TL"), QStringLiteral("Timor-Leste")},
        {QStringLiteral("GQ"), QStringLiteral("Guiné Equatorial")},
        {QStringLiteral("US"), QStringLiteral("Estados Unidos")},
        {QStringLiteral("GB"), QStringLiteral("Reino Unido")}
    };
    return names.value(code, code.isEmpty() ? QStringLiteral("Desconhecido") : code);
}

void IPTVService::buildCatalog()
{
    QHash<QString, QJsonObject> channelById;
    QHash<QString, QStringList> languagesByChannel;
    QHash<QString, QStringList> feedNamesByChannel;
    QHash<QString, QString> logoByChannel;
    QSet<QString> guideChannels;
    QHash<QString, QString> countryNames;
    QHash<QString, QString> categoryNames;
    QHash<QString, QVector<QJsonObject>> streamsByChannel;

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("languages"))) {
        const QJsonObject language = value.toObject();
        const QString code = language.value(QStringLiteral("code")).toString().trimmed();
        const QString name = language.value(QStringLiteral("name")).toString().trimmed();
        if (!code.isEmpty() && !name.isEmpty())
            m_languageNames.insert(code, name);
    }

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("channels"))) {
        const QJsonObject object = value.toObject();
        const QString id = object.value(QStringLiteral("id")).toString().trimmed();
        if (id.isEmpty() || object.value(QStringLiteral("is_nsfw")).toBool())
            continue;
        if (!object.value(QStringLiteral("closed")).toString().isEmpty())
            continue;
        channelById.insert(id, object);
    }

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("feeds"))) {
        const QJsonObject feed = value.toObject();
        const QString channel = feed.value(QStringLiteral("channel")).toString();
        if (channel.isEmpty())
            continue;

        const QStringList langs = jsonStringArray(feed.value(QStringLiteral("languages")));
        languagesByChannel[channel].append(langs);
        const QString feedName = feed.value(QStringLiteral("name")).toString().trimmed();
        if (!feedName.isEmpty())
            feedNamesByChannel[channel].push_back(feedName);
    }

    for (auto it = languagesByChannel.begin(); it != languagesByChannel.end(); ++it)
        it.value().removeDuplicates();
    for (auto it = feedNamesByChannel.begin(); it != feedNamesByChannel.end(); ++it)
        it.value().removeDuplicates();

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("logos"))) {
        const QJsonObject logo = value.toObject();
        const QString channel = logo.value(QStringLiteral("channel")).toString();
        const QString url = logo.value(QStringLiteral("url")).toString();
        if (!channel.isEmpty() && logo.value(QStringLiteral("in_use")).toBool()
            && !url.isEmpty() && !logoByChannel.contains(channel)) {
            logoByChannel.insert(channel, url);
        }
    }

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("guides"))) {
        const QJsonObject guide = value.toObject();
        const QString channel = guide.value(QStringLiteral("channel")).toString();
        if (!channel.isEmpty() && !guide.value(QStringLiteral("sources")).toArray().isEmpty())
            guideChannels.insert(channel);
    }

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("countries"))) {
        const QJsonObject country = value.toObject();
        const QString code = country.value(QStringLiteral("code")).toString();
        const QString name = country.value(QStringLiteral("name")).toString();
        if (!code.isEmpty() && !name.isEmpty())
            countryNames.insert(code, name);
    }

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("categories"))) {
        const QJsonObject category = value.toObject();
        const QString id = category.value(QStringLiteral("id")).toString();
        const QString name = category.value(QStringLiteral("name")).toString();
        if (!id.isEmpty())
            categoryNames.insert(id, name.isEmpty() ? id : name);
    }

    for (const QJsonValue &value : m_payloads.value(QStringLiteral("streams"))) {
        const QJsonObject stream = value.toObject();
        const QString channel = stream.value(QStringLiteral("channel")).toString();
        const QUrl url(stream.value(QStringLiteral("url")).toString());
        if (channel.isEmpty() || !channelById.contains(channel) || !url.isValid())
            continue;
        if (url.scheme() != QStringLiteral("http") && url.scheme() != QStringLiteral("https"))
            continue;
        streamsByChannel[channel].push_back(stream);
    }

    QVector<Channel> catalog;
    QStringList foundCountries;
    QStringList foundCategories;
    QStringList foundLanguages;
    int portugueseCount = 0;

    for (auto it = streamsByChannel.cbegin(); it != streamsByChannel.cend(); ++it) {
        const QString id = it.key();
        const QJsonObject metadata = channelById.value(id);
        const QStringList languageCodes = languagesByChannel.value(id);
        const bool isPortuguese = languageCodes.contains(QStringLiteral("por"));

        QVector<QJsonObject> options = it.value();
        std::sort(options.begin(), options.end(), [](const QJsonObject &a, const QJsonObject &b) {
            const bool aHeaders = !a.value(QStringLiteral("referrer")).toString().isEmpty()
                || !a.value(QStringLiteral("user_agent")).toString().isEmpty();
            const bool bHeaders = !b.value(QStringLiteral("referrer")).toString().isEmpty()
                || !b.value(QStringLiteral("user_agent")).toString().isEmpty();
            if (aHeaders != bHeaders)
                return !aHeaders;
            return qualityScore(a.value(QStringLiteral("quality")).toString())
                > qualityScore(b.value(QStringLiteral("quality")).toString());
        });

        const QJsonObject stream = options.first();
        Channel channel;
        channel.id = id;
        channel.name = metadata.value(QStringLiteral("name")).toString(id);
        channel.countryCode = metadata.value(QStringLiteral("country")).toString();
        channel.country = countryNames.value(channel.countryCode,
                                               countryNameFromCode(channel.countryCode));

        QStringList categories;
        for (const QString &categoryId : jsonStringArray(metadata.value(QStringLiteral("categories")))) {
            const QString name = categoryNames.value(categoryId, categoryId);
            categories.push_back(name);
            if (!foundCategories.contains(name, Qt::CaseInsensitive))
                foundCategories.push_back(name);
        }
        channel.categories = categories.isEmpty() ? QStringLiteral("Geral") : categories.join(QStringLiteral(", "));
        for (const QString &code : languageCodes) {
            const QString name = code == QStringLiteral("por")
                ? QStringLiteral("Português")
                : m_languageNames.value(code, languageNameForCode(code));
            if (!channel.languages.contains(name))
                channel.languages.push_back(name);
            if (!foundLanguages.contains(name, Qt::CaseInsensitive))
                foundLanguages.push_back(name);
        }
        channel.language = channel.languages.join(QStringLiteral(", "));
        channel.portuguese = isPortuguese;
        channel.feedName = feedNamesByChannel.value(id).join(QStringLiteral(", "));
        channel.logoUrl = logoByChannel.value(id);
        channel.streamUrl = stream.value(QStringLiteral("url")).toString();
        for (const QJsonObject &option : options) {
            const QString optionUrl = option.value(QStringLiteral("url")).toString().trimmed();
            if (!optionUrl.isEmpty() && !channel.streamUrls.contains(optionUrl))
                channel.streamUrls.push_back(optionUrl);
        }
        channel.quality = stream.value(QStringLiteral("quality")).toString();
        channel.streamLabel = streamLabels(stream);
        channel.referrer = stream.value(QStringLiteral("referrer")).toString();
        channel.userAgent = stream.value(QStringLiteral("user_agent")).toString();
        channel.requiresHeaders = !channel.referrer.isEmpty() || !channel.userAgent.isEmpty();
        channel.guideAvailable = guideChannels.contains(id);

        if (!foundCountries.contains(channel.country, Qt::CaseInsensitive))
            foundCountries.push_back(channel.country);
        if (channel.portuguese)
            ++portugueseCount;
        catalog.push_back(channel);
    }

    sortChannels(catalog);

    std::sort(foundCountries.begin(), foundCountries.end(), [](const QString &a, const QString &b) {
        if (a == QStringLiteral("Moçambique"))
            return b != QStringLiteral("Moçambique");
        if (b == QStringLiteral("Moçambique"))
            return false;
        return QString::localeAwareCompare(a, b) < 0;
    });
    std::sort(foundCategories.begin(), foundCategories.end(), [](const QString &a, const QString &b) {
        return QString::localeAwareCompare(a, b) < 0;
    });
    std::sort(foundLanguages.begin(), foundLanguages.end(), [](const QString &a, const QString &b) {
        if (a == QStringLiteral("Português"))
            return b != QStringLiteral("Português");
        if (b == QStringLiteral("Português"))
            return false;
        return QString::localeAwareCompare(a, b) < 0;
    });

    m_model.replaceChannels(catalog);
    m_total = catalog.size();
    m_portuguese = portugueseCount;
    m_guideSources = guideChannels.size();
    m_countries = foundCountries;
    m_categories = foundCategories;
    m_languages = foundLanguages;

    emit totalChannelsChanged();
    emit portugueseChannelsChanged();
    emit guideSourcesChanged();
    emit countriesChanged();
    emit categoriesChanged();
    emit languagesChanged();

    m_lastUpdated = QDateTime::currentDateTime().toString(QStringLiteral("dd/MM/yyyy HH:mm"));
    emit lastUpdatedChanged();
    saveCache(catalog);

    setStatus(QStringLiteral("%1 canais disponíveis · %2 em português")
              .arg(m_total).arg(m_portuguese));
    emit catalogReady();
}

void IPTVService::saveCache(const QVector<Channel> &channels)
{
    QJsonArray array;
    for (const Channel &c : channels) {
        QJsonObject o;
        o.insert(QStringLiteral("id"), c.id);
        o.insert(QStringLiteral("name"), c.name);
        o.insert(QStringLiteral("countryCode"), c.countryCode);
        o.insert(QStringLiteral("country"), c.country);
        o.insert(QStringLiteral("categories"), c.categories);
        o.insert(QStringLiteral("language"), c.language);
        QJsonArray languages;
        for (const QString &language : c.languages)
            languages.append(language);
        o.insert(QStringLiteral("languages"), languages);
        o.insert(QStringLiteral("feedName"), c.feedName);
        o.insert(QStringLiteral("logoUrl"), c.logoUrl);
        o.insert(QStringLiteral("streamUrl"), c.streamUrl);
        QJsonArray streamUrls;
        for (const QString &streamUrl : c.streamUrls)
            streamUrls.append(streamUrl);
        o.insert(QStringLiteral("streamUrls"), streamUrls);
        o.insert(QStringLiteral("quality"), c.quality);
        o.insert(QStringLiteral("streamLabel"), c.streamLabel);
        o.insert(QStringLiteral("portuguese"), c.portuguese);
        o.insert(QStringLiteral("guideAvailable"), c.guideAvailable);
        o.insert(QStringLiteral("requiresHeaders"), c.requiresHeaders);
        array.append(o);
    }

    QJsonObject root;
    root.insert(QStringLiteral("updated"), QDateTime::currentDateTime().toString(Qt::ISODate));
    root.insert(QStringLiteral("channels"), array);
    QSaveFile file(appDataFile(CacheFileName));
    if (file.open(QIODevice::WriteOnly)) {
        file.write(QJsonDocument(root).toJson(QJsonDocument::Compact));
        file.commit();
    }
}

void IPTVService::loadCache()
{
    QFile file(appDataFile(CacheFileName));
    if (!file.open(QIODevice::ReadOnly))
        return;

    QJsonParseError error;
    const QJsonDocument document = QJsonDocument::fromJson(file.readAll(), &error);
    if (error.error != QJsonParseError::NoError || !document.isObject())
        return;

    const QJsonObject root = document.object();
    QVector<Channel> cached;
    QStringList cachedCountries;
    QStringList cachedCategories;
    QStringList cachedLanguages;
    const QJsonArray array = root.value(QStringLiteral("channels")).toArray();
    for (const QJsonValue &value : array) {
        const QJsonObject o = value.toObject();
        Channel c;
        c.id = o.value(QStringLiteral("id")).toString();
        c.name = o.value(QStringLiteral("name")).toString();
        c.countryCode = o.value(QStringLiteral("countryCode")).toString();
        c.country = o.value(QStringLiteral("country")).toString();
        c.categories = o.value(QStringLiteral("categories")).toString();
        c.language = o.value(QStringLiteral("language")).toString();
        c.portuguese = o.value(QStringLiteral("portuguese")).toBool();
        for (const QJsonValue &language : o.value(QStringLiteral("languages")).toArray()) {
            const QString name = language.toString().trimmed();
            if (!name.isEmpty() && !c.languages.contains(name))
                c.languages.push_back(name);
        }
        if (c.languages.isEmpty()) {
            if (c.portuguese) {
                c.languages.push_back(QStringLiteral("Português"));
            } else {
                for (const QString &code : c.language.split(QStringLiteral(", "), Qt::SkipEmptyParts)) {
                    const QString name = languageNameForCode(code);
                    if (!c.languages.contains(name))
                        c.languages.push_back(name);
                }
            }
        }
        c.language = c.languages.join(QStringLiteral(", "));
        c.feedName = o.value(QStringLiteral("feedName")).toString();
        c.logoUrl = o.value(QStringLiteral("logoUrl")).toString();
        c.streamUrl = o.value(QStringLiteral("streamUrl")).toString();
        for (const QJsonValue &streamUrl : o.value(QStringLiteral("streamUrls")).toArray()) {
            const QString url = streamUrl.toString().trimmed();
            if (!url.isEmpty() && !c.streamUrls.contains(url))
                c.streamUrls.push_back(url);
        }
        if (c.streamUrls.isEmpty())
            c.streamUrls.push_back(c.streamUrl);
        c.quality = o.value(QStringLiteral("quality")).toString();
        c.streamLabel = o.value(QStringLiteral("streamLabel")).toString();
        c.guideAvailable = o.value(QStringLiteral("guideAvailable")).toBool();
        c.requiresHeaders = o.value(QStringLiteral("requiresHeaders")).toBool();
        if (!c.id.isEmpty() && !c.streamUrl.isEmpty()) {
            cached.push_back(c);
            if (!cachedCountries.contains(c.country, Qt::CaseInsensitive))
                cachedCountries.push_back(c.country);
            for (const QString &language : c.languages) {
                if (!cachedLanguages.contains(language, Qt::CaseInsensitive))
                    cachedLanguages.push_back(language);
            }
            const QStringList channelCategories = c.categories.split(QStringLiteral(", "),
                                                                      Qt::SkipEmptyParts);
            for (const QString &category : channelCategories) {
                if (!cachedCategories.contains(category, Qt::CaseInsensitive))
                    cachedCategories.push_back(category);
            }
        }
    }

    if (!cached.isEmpty()) {
        std::sort(cachedCountries.begin(), cachedCountries.end(), [](const QString &a, const QString &b) {
            if (a == QStringLiteral("Moçambique"))
                return b != QStringLiteral("Moçambique");
            if (b == QStringLiteral("Moçambique"))
                return false;
            return QString::localeAwareCompare(a, b) < 0;
        });
        std::sort(cachedCategories.begin(), cachedCategories.end(), [](const QString &a, const QString &b) {
            return QString::localeAwareCompare(a, b) < 0;
        });
        std::sort(cachedLanguages.begin(), cachedLanguages.end(), [](const QString &a, const QString &b) {
            if (a == QStringLiteral("Português"))
                return b != QStringLiteral("Português");
            if (b == QStringLiteral("Português"))
                return false;
            return QString::localeAwareCompare(a, b) < 0;
        });
        sortChannels(cached);
        m_model.replaceChannels(cached);
        m_total = cached.size();
        m_countries = cachedCountries;
        m_categories = cachedCategories;
        m_languages = cachedLanguages;
        for (const Channel &c : cached) {
            if (c.portuguese)
                ++m_portuguese;
        }
        emit totalChannelsChanged();
        emit portugueseChannelsChanged();
        emit countriesChanged();
        emit categoriesChanged();
        emit languagesChanged();
        m_lastUpdated = root.value(QStringLiteral("updated")).toString();
        emit lastUpdatedChanged();
        setStatus(QStringLiteral("Canais prontos para assistir."));
    }
}

void IPTVService::setSearch(const QString &text) { m_model.setSearchText(text); }
void IPTVService::setCountry(const QString &country) { m_model.setCountryFilter(country); }
void IPTVService::setCategory(const QString &category) { m_model.setCategoryFilter(category); }
void IPTVService::setLanguage(const QString &language) { m_model.setLanguageFilter(language); }
QVariantMap IPTVService::getChannel(int row) const { return m_model.get(row); }
