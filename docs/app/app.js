const API = "https://iptv-org.github.io/api";

const languageTranslations = {
  "pt-PT": { title: "Todos os canais", favorites: "Favoritos", home: "Início", refresh: "Atualizar", search: "Pesquisar canal, país ou categoria…", allCountries: "Todos os países", allCategories: "Todas as categorias", loading: "A carregar canais...", unavailable: "Este canal não está disponível.", channels: "canais" },
  "en-US": { title: "All channels", favorites: "Favorites", home: "Home", refresh: "Refresh", search: "Search channel, country or category…", allCountries: "All countries", allCategories: "All categories", loading: "Loading channels...", unavailable: "This channel is unavailable.", channels: "channels" },
  "es-ES": { title: "Todos los canales", favorites: "Favoritos", home: "Inicio", refresh: "Actualizar", search: "Buscar canal, país o categoría…", allCountries: "Todos los países", allCategories: "Todas las categorías", loading: "Cargando canales...", unavailable: "Este canal no está disponible.", channels: "canales" },
  "fr-FR": { title: "Toutes les chaînes", favorites: "Favoris", home: "Accueil", refresh: "Actualiser", search: "Rechercher une chaîne, un pays ou une catégorie…", allCountries: "Tous les pays", allCategories: "Toutes les catégories", loading: "Chargement des chaînes...", unavailable: "Cette chaîne est indisponible.", channels: "chaînes" },
  "it-IT": { title: "Tutti i canali", favorites: "Preferiti", home: "Inizio", refresh: "Aggiorna", search: "Cerca canale, paese o categoria…", allCountries: "Tutti i paesi", allCategories: "Tutte le categorie", loading: "Caricamento canali...", unavailable: "Questo canale non è disponibile.", channels: "canali" },
  "de-DE": { title: "Alle Sender", favorites: "Favoriten", home: "Start", refresh: "Aktualisieren", search: "Sender, Land oder Kategorie suchen…", allCountries: "Alle Länder", allCategories: "Alle Kategorien", loading: "Sender werden geladen...", unavailable: "Dieser Sender ist nicht verfügbar.", channels: "Sender" },
  "ja-JP": { title: "すべてのチャンネル", favorites: "お気に入り", home: "ホーム", refresh: "更新", search: "チャンネル名・国・カテゴリを検索…", allCountries: "すべての国", allCategories: "すべてのカテゴリ", loading: "チャンネルを読み込み中...", unavailable: "このチャンネルは利用できません。", channels: "チャンネル" },
  "zh-CN": { title: "全部频道", favorites: "收藏", home: "首页", refresh: "刷新", search: "搜索频道、国家或分类…", allCountries: "全部国家", allCategories: "全部分类", loading: "正在加载频道...", unavailable: "此频道不可用。", channels: "频道" },
  "ru-RU": { title: "Все каналы", favorites: "Избранное", home: "Главная", refresh: "Обновить", search: "Поиск канала, страны или категории…", allCountries: "Все страны", allCategories: "Все категории", loading: "Загрузка каналов...", unavailable: "Этот канал недоступен.", channels: "каналов" },
  "ar-SA": { title: "كل القنوات", favorites: "المفضلة", home: "الرئيسية", refresh: "تحديث", search: "ابحث عن قناة أو دولة أو فئة…", allCountries: "كل الدول", allCategories: "كل الفئات", loading: "جار تحميل القنوات...", unavailable: "هذه القناة غير متاحة.", channels: "قنوات" },
  "hi-IN": { title: "सभी चैनल", favorites: "पसंदीदा", home: "होम", refresh: "रिफ्रेश", search: "चैनल, देश या श्रेणी खोजें…", allCountries: "सभी देश", allCategories: "सभी श्रेणियाँ", loading: "चैनल लोड हो रहे हैं...", unavailable: "यह चैनल उपलब्ध नहीं है।", channels: "चैनल" },
  "ko-KR": { title: "모든 채널", favorites: "즐겨찾기", home: "홈", refresh: "새로고침", search: "채널, 국가 또는 카테고리 검색…", allCountries: "모든 국가", allCategories: "모든 카테고리", loading: "채널을 불러오는 중...", unavailable: "이 채널을 사용할 수 없습니다.", channels: "채널" },
  "sw-KE": { title: "Chaneli zote", favorites: "Vipendwa", home: "Nyumbani", refresh: "Sasisha", search: "Tafuta chaneli, nchi au kategoria…", allCountries: "Nchi zote", allCategories: "Vikundi vyote", loading: "Inapakia chaneli...", unavailable: "Chaneli hii haipatikani.", channels: "chaneli" }
};

const languages = [
  ["pt-PT", "Português"], ["en-US", "English"], ["es-ES", "Español"], ["fr-FR", "Français"],
  ["it-IT", "Italiano"], ["de-DE", "Deutsch"], ["ja-JP", "日本語"], ["zh-CN", "中文"],
  ["ru-RU", "Русский"], ["ar-SA", "العربية"], ["hi-IN", "हिन्दी"], ["ko-KR", "한국어"], ["sw-KE", "Kiswahili"]
];

const categoryTranslations = {
  "pt-PT": {"auto":"Automóveis","business":"Negócios","classic":"Clássicos","comedy":"Comédia","cooking":"Culinária","documentary":"Documentário","education":"Educação","entertainment":"Entretenimento","family":"Família","general":"Geral","kids":"Infantil","legislative":"Legislativo","lifestyle":"Estilo de vida","movies":"Filmes","music":"Música","news":"Notícias","outdoor":"Ar livre","relax":"Relaxar","religious":"Religioso","science":"Ciência","series":"Séries","shop":"Compras","sports":"Desporto","travel":"Viagens","weather":"Meteorologia"},
  "en-US": {"auto":"Auto","business":"Business","classic":"Classic","comedy":"Comedy","cooking":"Cooking","documentary":"Documentary","education":"Education","entertainment":"Entertainment","family":"Family","general":"General","kids":"Kids","legislative":"Legislative","lifestyle":"Lifestyle","movies":"Movies","music":"Music","news":"News","outdoor":"Outdoor","relax":"Relax","religious":"Religious","science":"Science","series":"Series","shop":"Shopping","sports":"Sports","travel":"Travel","weather":"Weather"},
  "es-ES": {"auto":"Automóviles","business":"Negocios","classic":"Clásicos","comedy":"Comedia","cooking":"Cocina","documentary":"Documentales","education":"Educación","entertainment":"Entretenimiento","family":"Familia","general":"General","kids":"Infantil","legislative":"Legislativo","lifestyle":"Estilo de vida","movies":"Películas","music":"Música","news":"Noticias","outdoor":"Al aire libre","relax":"Relajación","religious":"Religioso","science":"Ciencia","series":"Series","shop":"Compras","sports":"Deportes","travel":"Viajes","weather":"Tiempo"},
  "fr-FR": {"auto":"Automobile","business":"Affaires","classic":"Classique","comedy":"Comédie","cooking":"Cuisine","documentary":"Documentaire","education":"Éducation","entertainment":"Divertissement","family":"Famille","general":"Général","kids":"Enfants","legislative":"Législatif","lifestyle":"Style de vie","movies":"Films","music":"Musique","news":"Actualités","outdoor":"Plein air","relax":"Détente","religious":"Religion","science":"Science","series":"Séries","shop":"Shopping","sports":"Sports","travel":"Voyages","weather":"Météo"},
  "it-IT": {"auto":"Auto","business":"Affari","classic":"Classici","comedy":"Commedia","cooking":"Cucina","documentary":"Documentari","education":"Istruzione","entertainment":"Intrattenimento","family":"Famiglia","general":"Generale","kids":"Per bambini","legislative":"Legislativo","lifestyle":"Stile di vita","movies":"Film","music":"Musica","news":"Notizie","outdoor":"All'aperto","relax":"Relax","religious":"Religioso","science":"Scienza","series":"Serie","shop":"Shopping","sports":"Sport","travel":"Viaggi","weather":"Meteo"},
  "de-DE": {"auto":"Auto","business":"Wirtschaft","classic":"Klassisch","comedy":"Comedy","cooking":"Kochen","documentary":"Dokumentation","education":"Bildung","entertainment":"Unterhaltung","family":"Familie","general":"Allgemein","kids":"Kinder","legislative":"Politik","lifestyle":"Lifestyle","movies":"Filme","music":"Musik","news":"Nachrichten","outdoor":"Outdoor","relax":"Entspannung","religious":"Religion","science":"Wissenschaft","series":"Serien","shop":"Shopping","sports":"Sport","travel":"Reisen","weather":"Wetter"},
  "ja-JP": {"auto":"自動車","business":"ビジネス","classic":"クラシック","comedy":"コメディ","cooking":"料理","documentary":"ドキュメンタリー","education":"教育","entertainment":"エンターテインメント","family":"家族","general":"一般","kids":"子供向け","legislative":"議会","lifestyle":"ライフスタイル","movies":"映画","music":"音楽","news":"ニュース","outdoor":"アウトドア","relax":"リラックス","religious":"宗教","science":"科学","series":"シリーズ","shop":"ショッピング","sports":"スポーツ","travel":"旅行","weather":"天気"},
  "zh-CN": {"auto":"汽车","business":"商业","classic":"经典","comedy":"喜剧","cooking":"烹饪","documentary":"纪录片","education":"教育","entertainment":"娱乐","family":"家庭","general":"综合","kids":"儿童","legislative":"立法","lifestyle":"生活方式","movies":"电影","music":"音乐","news":"新闻","outdoor":"户外","relax":"轻松","religious":"宗教","science":"科学","series":"剧集","shop":"购物","sports":"体育","travel":"旅行","weather":"天气"},
  "ru-RU": {"auto":"Авто","business":"Бизнес","classic":"Классика","comedy":"Комедия","cooking":"Кулинария","documentary":"Документальные","education":"Образование","entertainment":"Развлечения","family":"Семейные","general":"Общие","kids":"Детские","legislative":"Законодательные","lifestyle":"Стиль жизни","movies":"Фильмы","music":"Музыка","news":"Новости","outdoor":"Активный отдых","relax":"Релакс","religious":"Религиозные","science":"Наука","series":"Сериалы","shop":"Покупки","sports":"Спорт","travel":"Путешествия","weather":"Погода"},
  "ar-SA": {"auto":"سيارات","business":"أعمال","classic":"كلاسيكي","comedy":"كوميديا","cooking":"طبخ","documentary":"وثائقي","education":"تعليم","entertainment":"ترفيه","family":"عائلي","general":"عام","kids":"أطفال","legislative":"تشريعي","lifestyle":"نمط حياة","movies":"أفلام","music":"موسيقى","news":"أخبار","outdoor":"هواء طلق","relax":"استرخاء","religious":"ديني","science":"علوم","series":"مسلسلات","shop":"تسوق","sports":"رياضة","travel":"سفر","weather":"طقس"},
  "hi-IN": {"auto":"ऑटो","business":"व्यवसाय","classic":"क्लासिक","comedy":"कॉमेडी","cooking":"खाना बनाना","documentary":"वृत्तचित्र","education":"शिक्षा","entertainment":"मनोरंजन","family":"परिवार","general":"सामान्य","kids":"बच्चे","legislative":"विधायी","lifestyle":"जीवनशैली","movies":"फिल्में","music":"संगीत","news":"समाचार","outdoor":"आउटडोर","relax":"आराम","religious":"धार्मिक","science":"विज्ञान","series":"सीरीज़","shop":"खरीदारी","sports":"खेल","travel":"यात्रा","weather":"मौसम"},
  "ko-KR": {"auto":"자동차","business":"비즈니스","classic":"클래식","comedy":"코미디","cooking":"요리","documentary":"다큐멘터리","education":"교육","entertainment":"엔터테인먼트","family":"패밀리","general":"일반","kids":"어린이","legislative":"의회","lifestyle":"라이프스타일","movies":"영화","music":"음악","news":"뉴스","outdoor":"야외","relax":"휴식","religious":"종교","science":"과학","series":"시리즈","shop":"쇼핑","sports":"스포츠","travel":"여행","weather":"날씨"},
  "sw-KE": {"auto":"Magari","business":"Biashara","classic":"Kawaida","comedy":"Vichekesho","cooking":"Kupika","documentary":"Hati","education":"Elimu","entertainment":"Burudani","family":"Familia","general":"Kawaida","kids":"Watoto","legislative":"Bunge","lifestyle":"Mtindo wa maisha","movies":"Filamu","music":"Muziki","news":"Habari","outdoor":"Nje","relax":"Kupumzika","religious":"Kidini","science":"Sayansi","series":"Vipindi","shop":"Ununuzi","sports":"Michezo","travel":"Safari","weather":"Hali ya hewa"}
};

let appLanguage = localStorage.getItem("cinotv-language") || "pt-PT";
let channels = [];
let logos = new Map();
let streams = new Map();
let countryNames = new Map();
let categoryNames = new Map();
let favoritesOnly = false;
let favorites = new Set(JSON.parse(localStorage.getItem("cinotv-favorites") || "[]"));
let hls = null;
let selectedChannelId = "";

const el = (id) => document.getElementById(id);

function tr(key) {
  return (languageTranslations[appLanguage] || languageTranslations["pt-PT"])[key]
    || languageTranslations["pt-PT"][key];
}

function trCategory(category) {
  const map = categoryTranslations[appLanguage] || categoryTranslations["pt-PT"] || categoryTranslations["en-US"];
  return map[category.toLower ? category.toLower() : category] || category;
}

async function fetchJson(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return response.json();
}

async function fetchOptionalJson(url) {
  try {
    return await fetchJson(url);
  } catch (error) {
    return [];
  }
}

async function loadCatalog() {
  el("status").textContent = tr("loading");
  el("channel-grid").innerHTML = "";
  try {
    const [channelData, streamData, logoData, countryData, categoryData] = await Promise.all([
      fetchOptionalJson(`${API}/channels.json`),
      fetchOptionalJson(`${API}/streams.json`),
      fetchOptionalJson(`${API}/logos.json`),
      fetchOptionalJson(`${API}/countries.json`),
      fetchOptionalJson(`${API}/categories.json`)
    ]);

    countryData.forEach((item) => item.code && countryNames.set(item.code, item.name || item.code));
    categoryData.forEach((item) => item.id && categoryNames.set(item.id, item.name || item.id));
    logoData.forEach((item) => item.channel && item.url && item.in_use && logos.set(item.channel, item.url));
    streamData.forEach((item) => {
      if (!item.channel || !item.url) return;
      if (!/^https?:\/\//.test(item.url)) return;
      const list = streams.get(item.channel) || [];
      if (!list.includes(item.url)) list.push(item.url);
      streams.set(item.channel, list);
    });

    channels = channelData
      .filter((channel) => !channel.is_nsfw && !channel.closed && streams.has(channel.id))
      .map((channel) => ({
        id: channel.id,
        name: channel.name || channel.id,
        countryCode: channel.country || "",
        country: countryNames.get(channel.country) || channel.country || "Desconhecido",
        categories: (channel.categories || []).map((id) => categoryNames.get(id) || id),
        logo: logos.get(channel.id) || "",
        streams: streams.get(channel.id) || []
      }));

    channels.sort((a, b) => {
      if (a.countryCode === "MZ" && b.countryCode !== "MZ") return -1;
      if (b.countryCode === "MZ" && a.countryCode !== "MZ") return 1;
      if (a.countryCode === "MZ" && b.countryCode === "MZ") {
        const nameA = a.name.toLowerCase();
        const nameB = b.name.toLowerCase();
        const priorityA = nameA.startsWith("reino infantil") ? 0 : (nameA.startsWith("ecotv") || nameA.startsWith("eco tv") ? 2 : 1);
        const priorityB = nameB.startsWith("reino infantil") ? 0 : (nameB.startsWith("ecotv") || nameB.startsWith("eco tv") ? 2 : 1);
        if (priorityA !== priorityB) return priorityA - priorityB;
      }
      return a.name.localeCompare(b.name);
    });

    populateFilters();
    applyFilters();
    el("status").textContent = "";
  } catch (error) {
    el("status").textContent = error.message === "countryNames is not defined"
      ? tr("unavailable")
      : error.message;
  }
}

function populateFilters() {
  const countryFilter = el("country-filter");
  const categoryFilter = el("category-filter");
  const countryValues = [...new Set(channels.map((item) => item.country))].sort((a, b) => {
    if (a === "Moçambique") return -1;
    if (b === "Moçambique") return 1;
    return a.localeCompare(b);
  });
  const categoryValues = [...new Set(channels.flatMap((item) => item.categories))].sort((a, b) => trCategory(a).localeCompare(trCategory(b)));

  countryFilter.innerHTML = `<option value="">${tr("allCountries")}</option>` + countryValues.map((item) => `<option value="${escapeHtml(item)}">${escapeHtml(item)}</option>`).join("");
  categoryFilter.innerHTML = `<option value="">${tr("allCategories")}</option>` + categoryValues.map((item) => `<option value="${escapeHtml(item)}">${escapeHtml(trCategory(item))}</option>`).join("");
}

function applyFilters() {
  const search = el("search").value.trim().toLowerCase();
  const country = el("country-filter").value;
  const category = el("category-filter").value;
  let filtered = channels.filter((channel) => {
    if (country && channel.country !== country) return false;
    if (category && !channel.categories.includes(category)) return false;
    if (favoritesOnly && !favorites.has(channel.id)) return false;
    if (search) {
      const haystack = `${channel.name} ${channel.country} ${channel.categories.join(" ")}`.toLowerCase();
      if (!haystack.includes(search)) return false;
    }
    return true;
  });

  el("channel-count").textContent = `${filtered.length} ${tr("channels")}`;
  el("channel-grid").innerHTML = filtered.map((channel) => `
    <button class="channel-card ${channel.id === selectedChannelId ? "active" : ""}" type="button" data-id="${escapeHtml(channel.id)}">
      ${channel.logo ? `<img class="channel-logo" src="${escapeHtml(channel.logo)}" alt="">` : `<span class="channel-logo" style="display:grid;place-items:center;color:#e7b45d;font-weight:800">${escapeHtml(channel.name.slice(0, 1).toUpper())}</span>`}
      <span class="channel-meta">
        <span class="channel-name">${escapeHtml(channel.name)}</span>
        <span class="channel-country">${escapeHtml(channel.country)}</span>
      </span>
      <span class="favorite" data-favorite="${escapeHtml(channel.id)}">${favorites.has(channel.id) ? "★" : "☆"}</span>
    </button>
  `).join("");

  document.querySelectorAll(".channel-card").forEach((card) => {
    card.addEventListener("click", (event) => {
      const favorite = event.target.closest("[data-favorite]");
      if (favorite) {
        event.stopPropagation();
        toggleFavorite(favorite.dataset.favorite);
        return;
      }
      playChannel(card.dataset.id);
    });
  });
}

function toggleFavorite(id) {
  if (favorites.has(id)) favorites.delete(id);
  else favorites.add(id);
  localStorage.setItem("cinotv-favorites", JSON.stringify([...favorites]));
  applyFilters();
}

function playChannel(id) {
  const channel = channels.find((item) => item.id === id);
  if (!channel || !channel.streams.length) return;
  selectedChannelId = id;
  el("player-title").textContent = channel.name;
  el("player-status").textContent = channel.country;
  const video = el("player");
  const url = channel.streams[0];
  if (hls) {
    hls.destroy();
    hls = null;
  }
  if (url.includes(".m3u8") && window.Hls && Hls.isSupported()) {
    hls = new Hls();
    hls.loadSource(url);
    hls.attachMedia(video);
  } else if (video.canPlayType("application/vnd.apple.mpegurl")) {
    video.src = url;
  } else {
    video.src = url;
  }
  video.play().catch(() => {
    el("player-status").textContent = tr("unavailable");
  });
  applyFilters();
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function setupLanguage() {
  const select = el("language-select");
  select.innerHTML = languages.map(([code, name]) => `<option value="${code}" ${code === appLanguage ? "selected" : ""}>${name}</option>`).join("");
  select.addEventListener("change", () => {
    appLanguage = select.value;
    localStorage.setItem("cinotv-language", appLanguage);
    applyTranslations();
    populateFilters();
    applyFilters();
  });
}

function applyTranslations() {
  document.documentElement.lang = appLanguage;
  el("search").placeholder = tr("search");
  el("refresh-button").textContent = tr("refresh");
  el("page-title").textContent = favoritesOnly ? tr("favorites") : tr("title");
  el("channel-heading").textContent = favoritesOnly ? tr("favorites") : tr("title");
}

function setupNavigation() {
  el("nav").innerHTML = `
    <button class="nav-button active" type="button" data-nav="home" title="${tr("home")}">⌂</button>
    <button class="nav-button" type="button" data-nav="favorites" title="${tr("favorites")}">★</button>
  `;
  el("nav").addEventListener("click", (event) => {
    const button = event.target.closest("[data-nav]");
    if (!button) return;
    document.querySelectorAll(".nav-button").forEach((item) => item.classList.remove("active"));
    button.classList.add("active");
    favoritesOnly = button.dataset.nav === "favorites";
    applyTranslations();
    applyFilters();
  });
}

el("search").addEventListener("input", applyFilters);
el("country-filter").addEventListener("change", applyFilters);
el("category-filter").addEventListener("change", applyFilters);
el("refresh-button").addEventListener("click", loadCatalog);

setupLanguage();
setupNavigation();
applyTranslations();
loadCatalog();
