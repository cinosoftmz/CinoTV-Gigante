import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia
import Qt.labs.settings

ApplicationWindow {
    id: root
    width: 1920
    height: 1080
    minimumWidth: 960
    minimumHeight: 640
    visible: true
    title: "CinoTV Gigante | Cinosoft"
    color: "#090909"

    property string activeSection: "all"
    property string selectedChannelName: ""
    property string selectedChannelId: ""
    property string playbackInfo: ""
    property bool favoritesMode: false
    property string selectedCategory: ""
    property string selectedLanguage: ""
    property string selectedDescriptionLanguage: "pt-PT"
    property string appLanguageCode: "pt-PT"
    property bool playerFullscreen: false
    property bool fullscreenControlsVisible: true
    property int visibilityBeforeFullscreen: Window.Windowed
    property var playbackCandidates: []
    property int playbackCandidateIndex: 0
    property var descriptionLanguageNames: ["Português", "English", "Español", "Français", "Italiano", "Deutsch", "日本語", "中文", "Русский", "العربية", "हिन्दी", "한국어", "Kiswahili"]
    property var descriptionLanguageCodes: ["pt-PT", "en-US", "es-ES", "fr-FR", "it-IT", "de-DE", "ja-JP", "zh-CN", "ru-RU", "ar-SA", "hi-IN", "ko-KR", "sw-KE"]
    property var appLanguageNames: descriptionLanguageNames
    Settings {
        id: appSettings
        category: "CinoTVGigante/Interface"
        property string savedAppLanguage: "pt-PT"
    }
    property var uiText: ({
        "pt-PT": {"home":"Início","all":"Todos os canais","favorites":"Favoritos","about":"Sobre o CinoTV","headline":"A tua televisão, num só lugar.","subtitle":"Canais ao vivo em um só lugar","live":"TV ao vivo","loading":"A carregar","refresh":"Atualizar","support":"Apoiar","search":"Pesquisar canal, país ou categoria…","allCountries":"Todos","allLanguages":"Todos os idiomas","categories":"CATEGORIAS","allCategories":"Todas","updated":"Atualizado","nowPlaying":"A REPRODUZIR","pause":"Pausar","play":"Reproduzir","stop":"Parar","mute":"Mudo","volume":"Volume","fullscreen":"Ecrã inteiro (F11)","playing":"A reproduzir","exit":"Sair","favoritesTitle":"Os teus favoritos","channels":"Todos os canais","notFound":"Não foram encontrados canais com estes filtros.\nTenta limpar a pesquisa ou atualizar o catálogo.","stopped":"Reprodução parada.","liveBadge":"LIVE","aboutTitle":"Conheça o CinoTV Gigante"},
        "en-US": {"home":"Home","all":"All channels","favorites":"Favorites","about":"About CinoTV","headline":"Your television, all in one place.","subtitle":"Live channels in one place","live":"Live TV","loading":"Loading","refresh":"Refresh","support":"Support","search":"Search channel, country or category…","allCountries":"All","allLanguages":"All languages","categories":"CATEGORIES","allCategories":"All","updated":"Updated","nowPlaying":"NOW PLAYING","pause":"Pause","play":"Play","stop":"Stop","mute":"Mute","volume":"Volume","fullscreen":"Full screen (F11)","playing":"Playing","exit":"Exit","favoritesTitle":"Your favorites","channels":"All channels","notFound":"No channels found with these filters.\nTry clearing the search or refreshing the catalog.","stopped":"Playback stopped.","liveBadge":"LIVE","aboutTitle":"Discover CinoTV Gigante"},
        "es-ES": {"home":"Inicio","all":"Todos los canales","favorites":"Favoritos","about":"Sobre CinoTV","headline":"Tu televisión, en un solo lugar.","subtitle":"Canales en vivo en un solo lugar","live":"TV en vivo","loading":"Cargando","refresh":"Actualizar","support":"Apoyar","search":"Buscar canal, país o categoría…","allCountries":"Todos","allLanguages":"Todos los idiomas","categories":"CATEGORÍAS","allCategories":"Todas","updated":"Actualizado","nowPlaying":"REPRODUCIENDO","pause":"Pausar","play":"Reproducir","stop":"Detener","mute":"Silencio","volume":"Volumen","fullscreen":"Pantalla completa (F11)","playing":"Reproduciendo","exit":"Salir","favoritesTitle":"Tus favoritos","channels":"Todos los canales","notFound":"No se encontraron canales con estos filtros.\nIntenta limpiar la búsqueda o actualizar el catálogo.","stopped":"Reproducción detenida.","liveBadge":"EN VIVO","aboutTitle":"Conoce CinoTV Gigante"},
        "fr-FR": {"home":"Accueil","all":"Toutes les chaînes","favorites":"Favoris","about":"À propos","headline":"Votre télévision, au même endroit.","subtitle":"Chaînes en direct réunies","live":"TV en direct","loading":"Chargement","refresh":"Actualiser","support":"Soutenir","search":"Rechercher une chaîne, un pays ou une catégorie…","allCountries":"Tous","allLanguages":"Toutes les langues","categories":"CATÉGORIES","allCategories":"Toutes","updated":"Mis à jour","nowPlaying":"LECTURE","pause":"Pause","play":"Lire","stop":"Arrêter","mute":"Muet","volume":"Volume","fullscreen":"Plein écran (F11)","playing":"Lecture en cours","exit":"Quitter","favoritesTitle":"Vos favoris","channels":"Toutes les chaînes","notFound":"Aucune chaîne trouvée avec ces filtres.\nEssayez de vider la recherche ou d'actualiser le catalogue.","stopped":"Lecture arrêtée.","liveBadge":"DIRECT","aboutTitle":"Découvrir CinoTV Gigante"},
        "it-IT": {"home":"Inizio","all":"Tutti i canali","favorites":"Preferiti","about":"Informazioni","headline":"La tua televisione, tutta qui.","subtitle":"Canali in diretta in un solo posto","live":"TV in diretta","loading":"Caricamento","refresh":"Aggiorna","support":"Sostieni","search":"Cerca canale, paese o categoria…","allCountries":"Tutti","allLanguages":"Tutte le lingue","categories":"CATEGORIE","allCategories":"Tutte","updated":"Aggiornato","nowPlaying":"IN RIPRODUZIONE","pause":"Pausa","play":"Riproduci","stop":"Ferma","mute":"Muto","volume":"Volume","fullscreen":"Schermo intero (F11)","playing":"In riproduzione","exit":"Esci","favoritesTitle":"I tuoi preferiti","channels":"Tutti i canali","notFound":"Nessun canale trovato con questi filtri.\nCancella la ricerca o aggiorna il catalogo.","stopped":"Riproduzione interrotta.","liveBadge":"LIVE","aboutTitle":"Scopri CinoTV Gigante"},
        "ja-JP": {"home":"ホーム","all":"すべてのチャンネル","favorites":"お気に入り","about":"CinoTVについて","headline":"テレビを、ひとつに。","subtitle":"ライブチャンネルをまとめて視聴","live":"ライブTV","loading":"読み込み中","refresh":"更新","support":"支援","search":"チャンネル名・国・カテゴリを検索…","allCountries":"すべて","allLanguages":"すべての言語","categories":"カテゴリー","allCategories":"すべて","updated":"更新","nowPlaying":"再生中","pause":"一時停止","play":"再生","stop":"停止","mute":"ミュート","volume":"音量","fullscreen":"全画面 (F11)","playing":"再生中","exit":"終了","favoritesTitle":"お気に入り","channels":"すべてのチャンネル","notFound":"この条件に一致するチャンネルはありません。\n検索をクリアするかカタログを更新してください。","stopped":"再生を停止しました。","liveBadge":"ライブ","aboutTitle":"CinoTV Giganteについて"},
        "zh-CN": {"home":"首页","all":"全部频道","favorites":"收藏","about":"关于CinoTV","headline":"你的电视，尽在一处。","subtitle":"一个地方观看全部直播频道","live":"直播电视","loading":"正在加载","refresh":"刷新","support":"支持","search":"搜索频道、国家或分类…","allCountries":"全部","allLanguages":"全部语言","categories":"分类","allCategories":"全部","updated":"已更新","nowPlaying":"正在播放","pause":"暂停","play":"播放","stop":"停止","mute":"静音","volume":"音量","fullscreen":"全屏 (F11)","playing":"正在播放","exit":"退出","favoritesTitle":"我的收藏","channels":"全部频道","notFound":"未找到符合筛选条件的频道。\n请清除搜索或刷新频道目录。","stopped":"播放已停止。","liveBadge":"直播","aboutTitle":"了解CinoTV Gigante"},
        "ru-RU": {"home":"Главная","all":"Все каналы","favorites":"Избранное","about":"О CinoTV","headline":"Твое телевидение в одном месте.","subtitle":"Прямые каналы в одном месте","live":"Прямой эфир","loading":"Загрузка","refresh":"Обновить","support":"Поддержать","search":"Поиск канала, страны или категории…","allCountries":"Все","allLanguages":"Все языки","categories":"КАТЕГОРИИ","allCategories":"Все","updated":"Обновлено","nowPlaying":"СЕЙЧАС ИДЕТ","pause":"Пауза","play":"Воспроизвести","stop":"Стоп","mute":"Без звука","volume":"Громкость","fullscreen":"Полный экран (F11)","playing":"Воспроизведение","exit":"Выйти","favoritesTitle":"Избранное","channels":"Все каналы","notFound":"По этим фильтрам каналы не найдены.\nОчистите поиск или обновите каталог.","stopped":"Воспроизведение остановлено.","liveBadge":"ЭФИР","aboutTitle":"Познакомьтесь с CinoTV Gigante"},
        "de-DE": {"home":"Start","all":"Alle Sender","favorites":"Favoriten","about":"Über CinoTV","headline":"Ihr Fernsehen, an einem Ort.","subtitle":"Live-Sender an einem Ort","live":"Live-TV","loading":"Wird geladen","refresh":"Aktualisieren","support":"Unterstützen","search":"Sender, Land oder Kategorie suchen…","allCountries":"Alle","allLanguages":"Alle Sprachen","categories":"KATEGORIEN","allCategories":"Alle","updated":"Aktualisiert","nowPlaying":"WIRD WIEDERGEGEBEN","pause":"Pause","play":"Wiedergeben","stop":"Stop","mute":"Stumm","volume":"Lautstärke","fullscreen":"Vollbild (F11)","playing":"Wird wiedergegeben","exit":"Beenden","favoritesTitle":"Ihre Favoriten","channels":"Alle Sender","notFound":"Keine Sender mit diesen Filtern gefunden.\nSuche löschen oder Katalog aktualisieren.","stopped":"Wiedergabe gestoppt.","liveBadge":"LIVE","aboutTitle":"CinoTV Gigante kennenlernen"},
        "ar-SA": {"home":"الرئيسية","all":"كل القنوات","favorites":"المفضلة","about":"عن CinoTV","headline":"التلفزيون في مكان واحد.","subtitle":"قنوات مباشرة في مكان واحد","live":"بث مباشر","loading":"جار التحميل","refresh":"تحديث","support":"دعم","search":"ابحث عن قناة أو دولة أو فئة…","allCountries":"الكل","allLanguages":"كل اللغات","categories":"الفئات","allCategories":"الكل","updated":"تم التحديث","nowPlaying":"يتم التشغيل","pause":"إيقاف مؤقت","play":"تشغيل","stop":"إيقاف","mute":"كتم الصوت","volume":"الصوت","fullscreen":"ملء الشاشة (F11)","playing":"قيد التشغيل","exit":"خروج","favoritesTitle":"المفضلة","channels":"كل القنوات","notFound":"لم يتم العثور على قنوات بهذه الفلاتر.\nامسح البحث أو حدّث الدليل.","stopped":"توقف التشغيل.","liveBadge":"مباشر","aboutTitle":"تعرف على CinoTV Gigante"},
        "hi-IN": {"home":"होम","all":"सभी चैनल","favorites":"पसंदीदा","about":"CinoTV के बारे में","headline":"आपका टीवी, एक ही जगह।","subtitle":"सभी लाइव चैनल एक जगह","live":"लाइव टीवी","loading":"लोड हो रहा है","refresh":"रिफ्रेश","support":"समर्थन","search":"चैनल, देश या श्रेणी खोजें…","allCountries":"सभी","allLanguages":"सभी भाषाएँ","categories":"श्रेणियाँ","allCategories":"सभी","updated":"अपडेट किया गया","nowPlaying":"चल रहा है","pause":"रोकें","play":"चलाएँ","stop":"बंद करें","mute":"म्यूट","volume":"वॉल्यूम","fullscreen":"पूर्ण स्क्रीन (F11)","playing":"चल रहा है","exit":"बाहर","favoritesTitle":"आपके पसंदीदा","channels":"सभी चैनल","notFound":"इन फ़िल्टरों से कोई चैनल नहीं मिला।\nखोज साफ़ करें या कैटलॉग रिफ्रेश करें।","stopped":"प्लेबैक बंद हुआ।","liveBadge":"लाइव","aboutTitle":"CinoTV Gigante जानें"},
        "ko-KR": {"home":"홈","all":"모든 채널","favorites":"즐겨찾기","about":"CinoTV 정보","headline":"TV를 한곳에서.","subtitle":"라이브 채널을 한곳에서","live":"라이브 TV","loading":"불러오는 중","refresh":"새로고침","support":"후원","search":"채널, 국가 또는 카테고리 검색…","allCountries":"전체","allLanguages":"모든 언어","categories":"카테고리","allCategories":"전체","updated":"업데이트됨","nowPlaying":"재생 중","pause":"일시정지","play":"재생","stop":"정지","mute":"음소거","volume":"볼륨","fullscreen":"전체 화면 (F11)","playing":"재생 중","exit":"나가기","favoritesTitle":"즐겨찾기","channels":"모든 채널","notFound":"필터와 일치하는 채널이 없습니다.\n검색을 지우거나 목록을 새로고침하세요.","stopped":"재생이 정지되었습니다.","liveBadge":"라이브","aboutTitle":"CinoTV Gigante 소개"},
        "sw-KE": {"home":"Nyumbani","all":"Chaneli zote","favorites":"Vipendwa","about":"Kuhusu CinoTV","headline":"Televisheni yako mahali pamoja.","subtitle":"Chaneli za moja kwa moja mahali pamoja","live":"TV moja kwa moja","loading":"Inapakia","refresh":"Sasisha","support":"Saidia","search":"Tafuta chaneli, nchi au kategoria…","allCountries":"Zote","allLanguages":"Lugha zote","categories":"VIKUNDI","allCategories":"Zote","updated":"Ilisasishwa","nowPlaying":"INACHEZA","pause":"Sitisha","play":"Cheza","stop":"Simamisha","mute":"Kimya","volume":"Sauti","fullscreen":"Skrini nzima (F11)","playing":"Inacheza","exit":"Toka","favoritesTitle":"Unazopenda","channels":"Chaneli zote","notFound":"Hakuna chaneli zilizopatikana kwa vichujio hivi.\nFuta utafutaji au sasisha katalogi.","stopped":"Uchezaji umesimamishwa.","liveBadge":"MOJA KWA MOJA","aboutTitle":"Jua CinoTV Gigante"}
    })

    property var uiTextExtensions: ({
        "pt-PT": {"explore":"EXPLORAR","catalog":"CATÁLOGO","channelsLabel":"canais","countriesLabel":"países","portugueseChannels":"canais em português","projectIntro":"Iniciativa social e tecnológica para explorar canais públicos de vários países.","viewDescription":"Ver descrição","preparing":"A preparar a televisão...","connecting":"A ligar a ","channelUnavailable":"Este canal não está disponível neste momento.","preparingStream":"A preparar a transmissão…","loadingStream":"A carregar dados da transmissão…","streamReady":"Transmissão preparada.","streamStalled":"A transmissão parou temporariamente.","streamEnded":"A transmissão terminou.","channelsIn":"Canais em ","internationalTransfer":"Transferência internacional","holder":"Titular","account":"Conta","currency":"Moeda","paypalChat":"PayPal / Conversar","chat":"Conversar","footer":"TELEVISÃO SEM FRONTEIRAS"},
        "en-US": {"explore":"EXPLORE","catalog":"CATALOG","channelsLabel":"channels","countriesLabel":"countries","portugueseChannels":"Portuguese channels","projectIntro":"A social and technological initiative to explore public channels from several countries.","viewDescription":"View description","preparing":"Preparing television...","connecting":"Connecting to ","channelUnavailable":"This channel is unavailable right now.","preparingStream":"Preparing the stream…","loadingStream":"Loading stream data…","streamReady":"Stream ready.","streamStalled":"The stream stopped temporarily.","streamEnded":"The stream has ended.","channelsIn":"Channels in ","internationalTransfer":"International transfer","holder":"Account holder","account":"Account","currency":"Currency","paypalChat":"PayPal / Chat","chat":"Chat","footer":"TELEVISION WITHOUT BORDERS"},
        "es-ES": {"explore":"EXPLORAR","catalog":"CATÁLOGO","channelsLabel":"canales","countriesLabel":"países","portugueseChannels":"canales en portugués","projectIntro":"Una iniciativa social y tecnológica para explorar canales públicos de varios países.","viewDescription":"Ver descripción","preparing":"Preparando la televisión...","connecting":"Conectando con ","channelUnavailable":"Este canal no está disponible en este momento.","preparingStream":"Preparando la transmisión…","loadingStream":"Cargando datos de la transmisión…","streamReady":"Transmisión preparada.","streamStalled":"La transmisión se detuvo temporalmente.","streamEnded":"La transmisión ha terminado.","channelsIn":"Canales en ","internationalTransfer":"Transferencia internacional","holder":"Titular","account":"Cuenta","currency":"Moneda","paypalChat":"PayPal / Conversar","chat":"Conversar","footer":"TELEVISIÓN SIN FRONTERAS"},
        "fr-FR": {"explore":"EXPLORER","catalog":"CATALOGUE","channelsLabel":"chaînes","countriesLabel":"pays","portugueseChannels":"chaînes en portugais","projectIntro":"Une initiative sociale et technologique pour explorer des chaînes publiques de plusieurs pays.","viewDescription":"Voir la description","preparing":"Préparation de la télévision...","connecting":"Connexion à ","channelUnavailable":"Cette chaîne est indisponible pour le moment.","preparingStream":"Préparation du flux…","loadingStream":"Chargement des données du flux…","streamReady":"Flux prêt.","streamStalled":"Le flux s'est arrêté temporairement.","streamEnded":"Le flux est terminé.","channelsIn":"Chaînes en ","internationalTransfer":"Virement international","holder":"Titulaire","account":"Compte","currency":"Devise","paypalChat":"PayPal / Discuter","chat":"Discuter","footer":"TÉLÉVISION SANS FRONTIÈRES"},
        "it-IT": {"explore":"ESPLORA","catalog":"CATALOGO","channelsLabel":"canali","countriesLabel":"paesi","portugueseChannels":"canali in portoghese","projectIntro":"Un'iniziativa sociale e tecnologica per esplorare canali pubblici di diversi Paesi.","viewDescription":"Vedi descrizione","preparing":"Preparazione della televisione...","connecting":"Connessione a ","channelUnavailable":"Questo canale non è disponibile al momento.","preparingStream":"Preparazione della trasmissione…","loadingStream":"Caricamento dati della trasmissione…","streamReady":"Trasmissione pronta.","streamStalled":"La trasmissione si è interrotta temporaneamente.","streamEnded":"La trasmissione è terminata.","channelsIn":"Canali in ","internationalTransfer":"Bonifico internazionale","holder":"Intestatario","account":"Conto","currency":"Valuta","paypalChat":"PayPal / Chat","chat":"Chat","footer":"TELEVISIONE SENZA FRONTIERE"},
        "de-DE": {"explore":"ENTDECKEN","catalog":"KATALOG","channelsLabel":"Sender","countriesLabel":"Länder","portugueseChannels":"Sender auf Portugiesisch","projectIntro":"Eine soziale und technische Initiative zum Erkunden öffentlicher Sender aus mehreren Ländern.","viewDescription":"Beschreibung ansehen","preparing":"Fernsehen wird vorbereitet...","connecting":"Verbindung zu ","channelUnavailable":"Dieser Sender ist derzeit nicht verfügbar.","preparingStream":"Übertragung wird vorbereitet…","loadingStream":"Übertragungsdaten werden geladen…","streamReady":"Übertragung bereit.","streamStalled":"Die Übertragung wurde vorübergehend unterbrochen.","streamEnded":"Die Übertragung wurde beendet.","channelsIn":"Sender auf ","internationalTransfer":"Internationale Überweisung","holder":"Kontoinhaber","account":"Konto","currency":"Währung","paypalChat":"PayPal / Chat","chat":"Chat","footer":"FERNSEHEN OHNE GRENZEN"},
        "ja-JP": {"explore":"探す","catalog":"カタログ","channelsLabel":"チャンネル","countriesLabel":"国","portugueseChannels":"ポルトガル語チャンネル","projectIntro":"複数の国の公共チャンネルを探すための社会・技術イニシアチブです。","viewDescription":"説明を見る","preparing":"テレビを準備中...","connecting":"接続中：","channelUnavailable":"このチャンネルは現在利用できません。","preparingStream":"配信を準備中…","loadingStream":"配信データを読み込み中…","streamReady":"配信の準備が完了しました。","streamStalled":"配信が一時停止しました。","streamEnded":"配信が終了しました。","channelsIn":"チャンネル：","internationalTransfer":"国際送金","holder":"口座名義","account":"口座","currency":"通貨","paypalChat":"PayPal / チャット","chat":"チャット","footer":"国境のないテレビ"},
        "zh-CN": {"explore":"探索","catalog":"目录","channelsLabel":"频道","countriesLabel":"国家","portugueseChannels":"葡萄牙语频道","projectIntro":"用于探索多个国家公共频道的社会与技术项目。","viewDescription":"查看说明","preparing":"正在准备电视...","connecting":"正在连接 ","channelUnavailable":"此频道当前不可用。","preparingStream":"正在准备直播…","loadingStream":"正在加载直播数据…","streamReady":"直播已准备好。","streamStalled":"直播已暂时停止。","streamEnded":"直播已结束。","channelsIn":"频道语言：","internationalTransfer":"国际转账","holder":"账户持有人","account":"账户","currency":"货币","paypalChat":"PayPal / 联系","chat":"联系","footer":"无国界电视"},
        "ru-RU": {"explore":"ОБЗОР","catalog":"КАТАЛОГ","channelsLabel":"каналов","countriesLabel":"стран","portugueseChannels":"каналы на португальском","projectIntro":"Социальная и технологическая инициатива для просмотра общедоступных каналов разных стран.","viewDescription":"Посмотреть описание","preparing":"Подготовка телевидения...","connecting":"Подключение к ","channelUnavailable":"Этот канал сейчас недоступен.","preparingStream":"Подготовка трансляции…","loadingStream":"Загрузка данных трансляции…","streamReady":"Трансляция готова.","streamStalled":"Трансляция временно остановлена.","streamEnded":"Трансляция завершена.","channelsIn":"Каналы на ","internationalTransfer":"Международный перевод","holder":"Владелец счёта","account":"Счёт","currency":"Валюта","paypalChat":"PayPal / Чат","chat":"Чат","footer":"ТЕЛЕВИДЕНИЕ БЕЗ ГРАНИЦ"},
        "ar-SA": {"explore":"استكشف","catalog":"الدليل","channelsLabel":"قنوات","countriesLabel":"دول","portugueseChannels":"قنوات برتغالية","projectIntro":"مبادرة اجتماعية وتقنية لاستكشاف القنوات العامة من عدة دول.","viewDescription":"عرض الوصف","preparing":"جارٍ إعداد التلفزيون...","connecting":"جارٍ الاتصال بـ ","channelUnavailable":"هذه القناة غير متاحة الآن.","preparingStream":"جارٍ إعداد البث…","loadingStream":"جارٍ تحميل بيانات البث…","streamReady":"البث جاهز.","streamStalled":"توقف البث مؤقتاً.","streamEnded":"انتهى البث.","channelsIn":"قنوات بـ ","internationalTransfer":"تحويل دولي","holder":"صاحب الحساب","account":"الحساب","currency":"العملة","paypalChat":"PayPal / محادثة","chat":"محادثة","footer":"تلفزيون بلا حدود"},
        "hi-IN": {"explore":"अन्वेषण","catalog":"कैटलॉग","channelsLabel":"चैनल","countriesLabel":"देश","portugueseChannels":"पुर्तगाली चैनल","projectIntro":"कई देशों के सार्वजनिक चैनल देखने के लिए सामाजिक और तकनीकी पहल।","viewDescription":"विवरण देखें","preparing":"टीवी तैयार हो रहा है...","connecting":"कनेक्ट हो रहा है ","channelUnavailable":"यह चैनल अभी उपलब्ध नहीं है।","preparingStream":"प्रसारण तैयार हो रहा है…","loadingStream":"प्रसारण डेटा लोड हो रहा है…","streamReady":"प्रसारण तैयार है।","streamStalled":"प्रसारण अस्थायी रूप से रुका।","streamEnded":"प्रसारण समाप्त हुआ।","channelsIn":"चैनल भाषा: ","internationalTransfer":"अंतरराष्ट्रीय ट्रांसफर","holder":"खाता धारक","account":"खाता","currency":"मुद्रा","paypalChat":"PayPal / बातचीत","chat":"बातचीत","footer":"सीमा से परे टेलीविजन"},
        "ko-KR": {"explore":"탐색","catalog":"목록","channelsLabel":"채널","countriesLabel":"국가","portugueseChannels":"포르투갈어 채널","projectIntro":"여러 나라의 공개 채널을 탐색하기 위한 사회 기술 프로젝트입니다.","viewDescription":"설명 보기","preparing":"TV를 준비하는 중...","connecting":"연결 중: ","channelUnavailable":"현재 이 채널을 사용할 수 없습니다.","preparingStream":"스트림을 준비하는 중…","loadingStream":"스트림 데이터를 불러오는 중…","streamReady":"스트림 준비 완료.","streamStalled":"스트림이 일시적으로 멈췄습니다.","streamEnded":"스트림이 종료되었습니다.","channelsIn":"채널 언어: ","internationalTransfer":"국제 송금","holder":"계좌 명의","account":"계좌","currency":"통화","paypalChat":"PayPal / 채팅","chat":"채팅","footer":"국경 없는 텔레비전"},
        "sw-KE": {"explore":"CHANGALIA","catalog":"KATALOGI","channelsLabel":"chaneli","countriesLabel":"nchi","portugueseChannels":"chaneli za Kireno","projectIntro":"Mradi wa kijamii na kiteknolojia wa kuchunguza chaneli za umma kutoka nchi mbalimbali.","viewDescription":"Tazama maelezo","preparing":"Inatayarisha televisheni...","connecting":"Inaunganisha na ","channelUnavailable":"Chaneli hii haipatikani kwa sasa.","preparingStream":"Inatayarisha utangazaji…","loadingStream":"Inapakia data ya utangazaji…","streamReady":"Utangazaji umetayarishwa.","streamStalled":"Utangazaji umesimamishwa kwa muda.","streamEnded":"Utangazaji umeisha.","channelsIn":"Chaneli za ","internationalTransfer":"Uhamisho wa kimataifa","holder":"Mmiliki wa akaunti","account":"Akaunti","currency":"Sarafu","paypalChat":"PayPal / Ongea","chat":"Ongea","footer":"TELEVISHENI BILA MPAKA"}
    })

    function trUi(key) {
        var language = uiText[appLanguageCode] || uiText["pt-PT"]
        var extension = uiTextExtensions[appLanguageCode] || uiTextExtensions["pt-PT"]
        return language[key] || extension[key] || uiText["pt-PT"][key] || uiTextExtensions["pt-PT"][key] || key
    }

    property var categoryTranslations: ({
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
    })

    function trCategory(categoryName) {
        if (!categoryName)
            return categoryName
        var names = categoryName.split(", ")
        var translations = categoryTranslations[appLanguageCode] || categoryTranslations["pt-PT"]
        for (var i = 0; i < names.length; ++i) {
            var key = names[i].trim().toLowerCase()
            if (appLanguageCode === "pt-PT") {
                if (key === "general") key = "general"
                else if (key === "news") key = "news"
                else if (key === "sports") key = "sports"
                else if (key === "kids") key = "kids"
                else if (key === "music") key = "music"
                else if (key === "movies") key = "movies"
            }
            if (translations[key])
                names[i] = translations[key]
        }
        return names.join(", ")
    }

    function localizedCategoryModel() {
        var result = [{original:"", label:trUi("allCategories")}]
        var categories = iptvService.categories || []
        for (var i = 0; i < categories.length; ++i) {
            result.push({original:categories[i], label:trCategory(categories[i])})
        }
        return result
    }

    function setAppLanguage(code) {
        if (descriptionLanguageCodes.indexOf(code) < 0)
            code = "pt-PT"
        appLanguageCode = code
        selectedDescriptionLanguage = code
        appSettings.savedAppLanguage = code
    }

    function supportIntroText() {
        var textByLanguage = ({
            "pt-PT": "Apoio voluntário para desenvolver novas tecnologias com a Cinosoft. Não é pagamento pelo serviço, não desbloqueia canais e não garante benefícios.",
            "en-US": "Voluntary support to develop new technologies with Cinosoft. It is not payment for the service, does not unlock channels and does not guarantee benefits.",
            "es-ES": "Apoyo voluntario para desarrollar nuevas tecnologías con Cinosoft. No es pago por el servicio, no desbloquea canales y no garantiza beneficios.",
            "fr-FR": "Soutien volontaire pour développer de nouvelles technologies avec Cinosoft. Ce n'est pas un paiement pour le service, cela ne débloque aucune chaîne et ne garantit aucun avantage.",
            "it-IT": "Sostegno volontario per sviluppare nuove tecnologie con Cinosoft. Non è un pagamento per il servizio, non sblocca canali e non garantisce vantaggi.",
            "de-DE": "Freiwillige Unterstützung zur Entwicklung neuer Technologien mit Cinosoft. Dies ist keine Zahlung für den Dienst, schaltet keine Sender frei und garantiert keine Vorteile.",
            "ja-JP": "Cinosoftで新しい技術を開発するための任意の支援です。サービスの料金ではなく、チャンネルを解除せず、特典も保証しません。",
            "zh-CN": "自愿支持 Cinosoft 开发新技术。这不是服务费用，不会解锁频道，也不保证任何回报。",
            "ru-RU": "Добровольная поддержка разработки новых технологий Cinosoft. Это не оплата услуги, каналы не разблокируются и преимущества не гарантируются.",
            "ar-SA": "دعم تطوعي لتطوير تقنيات جديدة مع Cinosoft. ليس دفعاً مقابل الخدمة، ولا يفتح القنوات ولا يضمن أي مزايا.",
            "hi-IN": "Cinosoft के साथ नई तकनीक विकसित करने हेतु स्वैच्छिक सहयोग। यह सेवा का भुगतान नहीं है, चैनल अनलॉक नहीं करता और लाभ की गारंटी नहीं देता।",
            "ko-KR": "Cinosoft와 새로운 기술을 개발하기 위한 자발적 후원입니다. 서비스 요금이 아니며 채널을 해제하거나 혜택을 보장하지 않습니다.",
            "sw-KE": "Msaada wa hiari wa kutengeneza teknolojia mpya na Cinosoft. Si malipo ya huduma, haufungui chaneli na hauhakikishi manufaa."
        })
        return textByLanguage[appLanguageCode] || textByLanguage["pt-PT"]
    }

    function worldTitleText() {
        var textByLanguage = ({
            "pt-PT":"O mundo em transmissão.",
            "en-US":"The world is on air.",
            "es-ES":"El mundo en transmisión.",
            "fr-FR":"Le monde en direct.",
            "it-IT":"Il mondo in diretta.",
            "de-DE":"Die Welt sendet live.",
            "ja-JP":"世界をオンエアで。",
            "zh-CN":"世界正在直播。",
            "ru-RU":"Мир в эфире.",
            "ar-SA":"العالم يبث الآن.",
            "hi-IN":"दुनिया प्रसारण में।",
            "ko-KR":"세상과 연결된 방송.",
            "sw-KE":"Dunia inayoangaza."
        })
        return textByLanguage[appLanguageCode] || textByLanguage["pt-PT"]
    }

    property var descriptionsByLanguage: ({
        "pt-PT": "O CinoTV Gigante é uma iniciativa de serviço social digital da Cinosoft, criada para tornar mais simples encontrar e acompanhar canais de televisão públicos de vários países. A aplicação reúne notícias, cultura, desporto, entretenimento e conteúdos locais num só lugar. Pesquise por nome, explore países e categorias, escolha o idioma e guarde os seus canais favoritos. A reprodução depende da disponibilidade de cada emissora e da ligação à Internet; alguns canais podem estar indisponíveis ou ter restrições regionais. O projeto é gratuito e não vende acesso aos canais. Quem quiser pode apoiar voluntariamente o desenvolvimento de novas tecnologias com a Cinosoft. O apoio não é uma taxa, não desbloqueia canais e não garante benefícios.",
        "en-US": "CinoTV Gigante is a digital social-service initiative by Cinosoft, created to make public television channels from different countries easier to find and watch. It brings news, culture, sports, entertainment and local content together in one place. Search by name, browse countries and categories, choose a language and save favorite channels. Playback depends on each broadcaster and your internet connection; some channels may be offline or region-restricted. The project is free and does not sell channel access. Anyone may voluntarily support the development of new technology with Cinosoft. Support is not a fee, does not unlock channels and does not guarantee benefits.",
        "es-ES": "CinoTV Gigante es una iniciativa digital de servicio social de Cinosoft, creada para facilitar la búsqueda y el acceso a canales de televisión públicos de distintos países. Reúne noticias, cultura, deportes, entretenimiento y contenidos locales en un solo lugar. Busca por nombre, explora países y categorías, elige un idioma y guarda tus canales favoritos. La reproducción depende de cada emisora y de tu conexión a Internet; algunos canales pueden estar fuera de servicio o tener restricciones regionales. El proyecto es gratuito y no vende acceso a los canales. Quien lo desee puede apoyar voluntariamente el desarrollo de nuevas tecnologías con Cinosoft. El apoyo no es una tarifa, no desbloquea canales ni garantiza beneficios.",
        "fr-FR": "CinoTV Gigante est une initiative numérique de service social de Cinosoft, conçue pour faciliter la recherche et le visionnage de chaînes de télévision publiques de différents pays. Elle rassemble actualités, culture, sport, divertissement et contenus locaux. Recherchez une chaîne, parcourez les pays et les catégories, choisissez une langue et enregistrez vos favoris. La lecture dépend de chaque diffuseur et de votre connexion Internet ; certaines chaînes peuvent être indisponibles ou limitées selon la région. Le projet est gratuit et ne vend pas l'accès aux chaînes. Chacun peut soutenir volontairement le développement de nouvelles technologies avec Cinosoft. Ce soutien n'est pas un paiement, ne débloque aucune chaîne et ne garantit aucun avantage.",
        "it-IT": "CinoTV Gigante è un'iniziativa digitale di servizio sociale di Cinosoft, nata per rendere più semplice trovare e guardare canali televisivi pubblici di diversi Paesi. Riunisce notizie, cultura, sport, intrattenimento e contenuti locali. Cerca per nome, esplora Paesi e categorie, scegli la lingua e salva i tuoi canali preferiti. La riproduzione dipende dall'emittente e dalla connessione Internet; alcuni canali possono non essere disponibili o avere limitazioni regionali. Il progetto è gratuito e non vende l'accesso ai canali. Chi lo desidera può sostenere volontariamente lo sviluppo di nuove tecnologie con Cinosoft. Il sostegno non è una tariffa, non sblocca canali e non garantisce vantaggi.",
        "ja-JP": "CinoTV Giganteは、さまざまな国の公開テレビチャンネルを簡単に見つけて視聴できるようにする、Cinosoftのデジタル社会貢献プロジェクトです。ニュース、文化、スポーツ、エンターテインメント、地域の番組をひとつにまとめています。チャンネル名で検索し、国やカテゴリを閲覧し、言語を選び、お気に入りを保存できます。再生は各放送局の配信状況とインターネット接続に左右され、地域制限や停止中のチャンネルもあります。このプロジェクトは無料で、視聴アクセスを販売しません。希望する方は、Cinosoftの新しい技術開発を任意で支援できます。支援は料金ではなく、チャンネルの解除や特典を保証するものではありません。",
        "zh-CN": "CinoTV Gigante 是 Cinosoft 发起的数字社会服务项目，旨在让人们更方便地查找和观看不同国家公开提供的电视频道。平台汇集新闻、文化、体育、娱乐和本地内容。你可以按名称搜索、浏览国家和分类、选择语言并收藏频道。播放取决于电视台的信号和网络连接；部分频道可能暂时无法播放或有地区限制。项目免费，不出售频道访问权限。任何人都可以自愿支持 Cinosoft 开发更多实用技术。支持不是费用，不会解锁频道，也不保证任何回报。",
        "ru-RU": "CinoTV Gigante — цифровой социальный проект Cinosoft, созданный для удобного поиска и просмотра общедоступных телеканалов разных стран. Здесь собраны новости, культура, спорт, развлечения и местные программы. Ищите каналы по названию, просматривайте страны и категории, выбирайте язык и сохраняйте избранное. Просмотр зависит от вещателя и интернет-соединения; некоторые каналы могут быть недоступны или ограничены по региону. Проект бесплатный и не продаёт доступ к каналам. Желающие могут добровольно поддержать разработку новых технологий вместе с Cinosoft. Поддержка не является платой, не открывает каналы и не гарантирует преимуществ.",
        "de-DE": "CinoTV Gigante ist eine digitale Initiative für sozialen Nutzen von Cinosoft. Sie macht es einfacher, öffentlich verfügbare Fernsehsender aus verschiedenen Ländern zu finden und anzusehen. Die App vereint Nachrichten, Kultur, Sport, Unterhaltung und lokale Inhalte. Suchen Sie nach Namen, stöbern Sie in Ländern und Kategorien, wählen Sie eine Sprache und speichern Sie Favoriten. Die Wiedergabe hängt vom Sender und der Internetverbindung ab; manche Sender sind nicht verfügbar oder regional beschränkt. Das Projekt ist kostenlos und verkauft keinen Senderzugang. Wer möchte, kann die Entwicklung neuer Technologien mit Cinosoft freiwillig unterstützen. Die Unterstützung ist keine Gebühr, schaltet keine Sender frei und garantiert keine Vorteile.",
        "ar-SA": "CinoTV Gigante مبادرة رقمية للخدمة الاجتماعية من Cinosoft، تهدف إلى تسهيل العثور على القنوات التلفزيونية العامة ومشاهدتها من بلدان مختلفة. تجمع الأخبار والثقافة والرياضة والترفيه والمحتوى المحلي في مكان واحد. ابحث باسم القناة، واستكشف البلدان والفئات، واختر اللغة واحفظ قنواتك المفضلة. يعتمد التشغيل على توفر البث لدى المحطة وعلى اتصال الإنترنت؛ وقد تتوقف بعض القنوات أو تخضع لقيود جغرافية. المشروع مجاني ولا يبيع الوصول إلى القنوات. يمكن لمن يرغب تقديم دعم طوعي لتطوير تقنيات جديدة مع Cinosoft. الدعم ليس رسماً، ولا يفتح القنوات، ولا يضمن أي مزايا.",
        "hi-IN": "CinoTV Gigante, Cinosoft की एक डिजिटल सामाजिक सेवा पहल है, जिसका उद्देश्य अलग-अलग देशों के सार्वजनिक टीवी चैनलों को ढूँढ़ना और देखना आसान बनाना है। इसमें समाचार, संस्कृति, खेल, मनोरंजन और स्थानीय सामग्री एक ही जगह मिलती है। नाम से खोजें, देशों और श्रेणियों को देखें, भाषा चुनें और पसंदीदा चैनल सहेजें। प्रसारण चैनल की उपलब्धता और इंटरनेट कनेक्शन पर निर्भर करता है; कुछ चैनल बंद हो सकते हैं या क्षेत्रीय प्रतिबंध लगा सकते हैं। यह परियोजना निःशुल्क है और चैनल देखने की पहुँच नहीं बेचती। इच्छुक लोग Cinosoft के साथ नई तकनीक विकसित करने के लिए स्वेच्छा से सहयोग कर सकते हैं। सहयोग कोई शुल्क नहीं है, चैनल अनलॉक नहीं करता और किसी लाभ की गारंटी नहीं देता।",
        "ko-KR": "CinoTV Gigante는 여러 나라의 공개 TV 채널을 쉽게 찾고 시청할 수 있도록 만든 Cinosoft의 디지털 사회공헌 프로젝트입니다. 뉴스, 문화, 스포츠, 엔터테인먼트와 지역 콘텐츠를 한곳에 모았습니다. 이름으로 검색하고 국가와 카테고리를 둘러보며 언어를 선택하고 즐겨찾기를 저장할 수 있습니다. 재생은 방송사의 송출 여부와 인터넷 연결에 따라 달라지며, 일부 채널은 중단되거나 지역 제한이 있을 수 있습니다. 프로젝트는 무료이며 채널 이용권을 판매하지 않습니다. 원하는 사람은 Cinosoft와 함께 새로운 기술을 개발하는 일을 자발적으로 후원할 수 있습니다. 후원은 요금이 아니며 채널을 해제하거나 혜택을 보장하지 않습니다.",
        "sw-KE": "CinoTV Gigante ni mradi wa huduma ya kijamii wa kidijitali kutoka Cinosoft, ulioundwa kurahisisha kutafuta na kutazama chaneli za televisheni za umma kutoka nchi mbalimbali. Unaleta pamoja habari, utamaduni, michezo, burudani na vipindi vya eneo lako. Tafuta kwa jina, vinjari nchi na makundi, chagua lugha na hifadhi chaneli unazopenda. Uchezaji hutegemea upatikanaji wa matangazo na muunganisho wa intaneti; baadhi ya chaneli zinaweza kuwa nje ya hewa au kuwa na vizuizi vya eneo. Mradi ni bure na hauuzi ufikiaji wa chaneli. Mtu yeyote anaweza kusaidia kwa hiari kutengeneza teknolojia mpya pamoja na Cinosoft. Msaada si ada, haufungui chaneli na hauhakikishi manufaa."
    })

    function localizedDescription() {
        return descriptionsByLanguage[selectedDescriptionLanguage] || descriptionsByLanguage["pt-PT"]
    }

    onPlayerFullscreenChanged: {
        if (playerFullscreen) {
            fullscreenVolume.value = volumeControl.value
            fullscreenMute.checked = muteButton.checked
            showFullscreenControls()
        } else {
            volumeControl.value = fullscreenVolume.value
            muteButton.checked = fullscreenMute.checked
            fullscreenControlsTimer.stop()
        }
    }

    function playChannel(channel) {
        if (!channel || !channel.streamUrl)
            return
        root.selectedChannelId = channel.id
        root.selectedChannelName = channel.name
        root.playbackCandidates = channel.streamUrls && channel.streamUrls.length
            ? channel.streamUrls
            : [channel.streamUrl]
        root.playbackCandidateIndex = 0
        player.stop()
        player.source = root.playbackCandidates[0]
        player.play()
        root.playbackInfo = root.trUi("connecting") + channel.name
    }

    function playNextCandidate() {
        if (root.playbackCandidateIndex + 1 >= root.playbackCandidates.length)
            return false
        ++root.playbackCandidateIndex
        player.stop()
        player.source = root.playbackCandidates[root.playbackCandidateIndex]
        player.play()
        return true
    }

    function playFirstChannel() {
        if (root.selectedChannelId.length > 0)
            return
        if (iptvService.channels.count > 0)
            playChannel(iptvService.getChannel(0))
    }

    function toggleVideoFullscreen() {
        if (root.playerFullscreen) {
            root.playerFullscreen = false
            root.visibility = root.visibilityBeforeFullscreen
            return
        }

        root.visibilityBeforeFullscreen = root.visibility
        root.fullscreenControlsVisible = true
        root.playerFullscreen = true
        root.visibility = Window.FullScreen
        fullscreenControlsTimer.restart()
    }

    function showFullscreenControls() {
        root.fullscreenControlsVisible = true
        fullscreenControlsTimer.restart()
    }

    MediaPlayer {
        id: player
        source: ""
        audioOutput: AudioOutput {
            id: audio
            volume: root.playerFullscreen ? fullscreenVolume.value : volumeControl.value
            muted: root.playerFullscreen ? fullscreenMute.checked : muteButton.checked
        }
        videoOutput: root.playerFullscreen ? fullscreenVideoSurface : videoSurface

        onErrorOccurred: function(error, errorString) {
            if (!root.playNextCandidate())
                root.playbackInfo = root.trUi("channelUnavailable")
        }
        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.LoadingMedia)
                root.playbackInfo = root.trUi("preparingStream")
            else if (mediaStatus === MediaPlayer.BufferingMedia)
                root.playbackInfo = root.trUi("loadingStream")
            else if (mediaStatus === MediaPlayer.BufferedMedia)
                root.playbackInfo = root.trUi("streamReady")
            else if (mediaStatus === MediaPlayer.StalledMedia)
                root.playbackInfo = root.trUi("streamStalled")
            else if (mediaStatus === MediaPlayer.InvalidMedia)
                if (!root.playNextCandidate())
                    root.playbackInfo = root.trUi("channelUnavailable")
            else if (mediaStatus === MediaPlayer.EndOfMedia)
                root.playbackInfo = root.trUi("streamEnded")
        }
        onPlayingChanged: {
            if (playing)
                root.playbackInfo = root.trUi("live").toUpperCase()
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#17181C" }
            GradientStop { position: 0.42; color: "#0D0F13" }
            GradientStop { position: 1.0; color: "#08090B" }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.preferredWidth: 68
            Layout.fillHeight: true
            color: "#0B0C0F"
            border.color: "#24272E"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 7
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Image {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        Layout.alignment: Qt.AlignHCenter
                        source: "cinotv-logo.svg"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        SequentialAnimation on scale {
                            loops: Animation.Infinite
                            NumberAnimation { to: 1.06; duration: 1400; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1.0; duration: 1400; easing.type: Easing.InOutSine }
                        }
                    }
                    Column {
                        visible: false
                        spacing: 0
                        Text { text: "CinoTV"; color: "#F5F7FB"; font.pixelSize: 20; font.bold: true }
                        Text { text: "G I G A N T E"; color: "#91A1B8"; font.pixelSize: 8; font.letterSpacing: 2 }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#20242B" }

                Text {
                    text: root.trUi("explore")
                    visible: false
                    color: "#657891"
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.5
                }

                Repeater {
                    model: [
                        {key: "home", symbol: "⌂"},
                        {key: "all", symbol: "▤"},
                        {key: "favorites", symbol: "☆"},
                        {key: "about", symbol: "ⓘ"}
                    ]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        height: 44
                        radius: 10
                        scale: navHover.containsMouse || root.activeSection === modelData.key ? 1.04 : 1.0
                        color: root.activeSection === modelData.key ? "#8E101A" : navHover.containsMouse ? "#17191E" : "transparent"
                        border.color: root.activeSection === modelData.key ? "#B82A35" : "transparent"
                        border.width: 1
                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 180 } }
                        Behavior on border.color { ColorAnimation { duration: 180 } }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 0
                            anchors.rightMargin: 0
                            spacing: 0
                            Text {
                                text: modelData.symbol
                                color: root.activeSection === modelData.key ? "#E50914" : "#8DA0B9"
                                font.pixelSize: 19
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                            }
                            Text {
                                text: root.trUi(modelData.key)
                                visible: false
                                color: root.activeSection === modelData.key ? "#F4F7FC" : "#AAB8CA"
                                font.pixelSize: 12
                                font.bold: root.activeSection === modelData.key
                            }
                        }
                        MouseArea {
                            id: navHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData.key === "about") {
                                    aboutDialog.open()
                                } else {
                                    root.activeSection = modelData.key
                                    root.favoritesMode = modelData.key === "favorites"
                                    iptvService.channels.setFavoritesOnly(root.favoritesMode)
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    visible: false
                    radius: 12
                    color: "#121212"
                    border.color: "#292929"
                    implicitHeight: catalogSummary.implicitHeight + 22

                    ColumnLayout {
                        id: catalogSummary
                        anchors.fill: parent
                        anchors.margins: 11
                        spacing: 9

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: root.trUi("catalog")
                                color: "#858585"
                                font.pixelSize: 9
                                font.bold: true
                                font.letterSpacing: 1.2
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                id: appLanguagePicker
                                Layout.preferredWidth: 44
                                Layout.preferredHeight: 35
                                text: "🌐"
                                onClicked: appLanguageMenu.open()
                                background: Rectangle {
                                    radius: 9
                                    color: appLanguagePicker.hovered ? "#C02A35" : "#171717"
                                    border.color: "#D93440"
                                    Behavior on color { ColorAnimation { duration: 150 } }
                                }
                                contentItem: Text {
                                    anchors.fill: parent
                                    text: "◎"
                                    color: "#E7E7E7"
                                    font.pixelSize: 20
                                    font.bold: true
                                    verticalAlignment: Text.AlignVCenter
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }
                            Menu {
                                id: appLanguageMenu
                                y: appLanguagePicker.height
                                width: 190
                                Repeater {
                                    model: root.descriptionLanguageNames
                                    delegate: MenuItem {
                                        text: modelData
                                        checked: root.appLanguageCode === root.descriptionLanguageCodes[index]
                                        checkable: true
                                        onTriggered: {
                                            root.setAppLanguage(root.descriptionLanguageCodes[index], true)
                                        }
                                    }
                                }
                            }
                            Rectangle {
                                width: 7
                                height: 7
                                radius: 4
                                color: iptvService.loading ? "#E7B458" : "#57C995"
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: iptvService.totalChannels.toString()
                                    color: "#F5F5F5"
                                    font.pixelSize: 21
                                    font.bold: true
                                }
                                Text { text: root.trUi("channelsLabel"); color: "#7F7F7F"; font.pixelSize: 9 }
                            }
                            Rectangle {
                                width: 1
                                height: 38
                                color: "#303030"
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: iptvService.countries.length.toString()
                                    color: "#F5F5F5"
                                    font.pixelSize: 21
                                    font.bold: true
                                }
                                Text { text: root.trUi("countriesLabel"); color: "#7F7F7F"; font.pixelSize: 9 }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 1
                            color: "#252525"
                        }

                        Text {
                            Layout.fillWidth: true
                            text: iptvService.portugueseChannels + " " + root.trUi("portugueseChannels")
                            color: "#B7B7B7"
                            font.pixelSize: 9
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    visible: false
                    radius: 12
                    color: "#111E30"
                    border.color: "#263A55"
                    implicitHeight: projectSummary.implicitHeight + 22
                    ColumnLayout {
                        id: projectSummary
                        anchors.fill: parent
                        anchors.margins: 11
                        spacing: 7
                        Text {
                            text: "CINOSOFT"
                            color: "#E7B45B"
                            font.pixelSize: 10
                            font.bold: true
                            font.letterSpacing: 1.2
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.trUi("projectIntro")
                            color: "#C4D0DF"
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }
                        Button {
                            Layout.fillWidth: true
                            text: root.trUi("viewDescription")
                            onClicked: aboutDialog.open()
                            background: Rectangle { radius: 7; color: "#1A2A40"; border.color: "#304763" }
                            contentItem: Text {
                                text: root.trUi("viewDescription")
                                color: "#DCE5F1"
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }
                Text { visible: false; text: "CinoTV 2.2.0"; color: "#52647B"; font.pixelSize: 9 }

                Button {
                    id: sideLanguageButton
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    text: "◎"
                    onClicked: sideLanguagePopup.open()
                    ToolTip.visible: hovered
                    ToolTip.delay: 500
                    ToolTip.text: root.trUi("allLanguages")
                    background: Rectangle {
                        radius: 10
                        color: sideLanguageButton.hovered ? "#C02A35" : "#17191E"
                        border.color: "#D93440"
                        border.width: 1
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                    contentItem: Text {
                        text: "◎"
                        color: "#F1F4F9"
                        font.pixelSize: 20
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 14
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 3
                    Text {
                        text: "CinoTV Gigante"
                        color: "#E7B45B"
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.4
                    }
                    Text {
                        text: root.activeSection === "home" ? root.trUi("headline") : (root.activeSection === "all" ? root.trUi("channels") : root.activeSection === "favorites" ? root.trUi("favoritesTitle") : root.trUi("about"))
                        color: "#F2F5FA"
                        font.pixelSize: 24
                        font.bold: true
                    }
                    Text {
                        text: root.trUi("subtitle")
                        color: "#9A9A9A"
                        font.pixelSize: 12
                    }
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    radius: 9
                    color: "#171717"
                    border.color: "#303030"
                    width: 104
                    height: 35
                    Row {
                        anchors.centerIn: parent
                        spacing: 7
                        Rectangle {
                            id: liveStatusDot
                            width: 7; height: 7; radius: 4
                            color: iptvService.loading && iptvService.channels.count === 0
                                   ? "#E7B458" : "#57C995"
                            anchors.verticalCenter: parent.verticalCenter
                            SequentialAnimation on scale {
                                loops: Animation.Infinite
                                NumberAnimation { to: 1.55; duration: 700; easing.type: Easing.InOutSine }
                                NumberAnimation { to: 1.0; duration: 700; easing.type: Easing.InOutSine }
                            }
                        }
                        Text {
                            text: iptvService.loading && iptvService.channels.count === 0
                                  ? root.trUi("loading") : root.trUi("live")
                            color: "#C8D4E4"
                            font.pixelSize: 10
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
                Button {
                    visible: iptvService.channels.count === 0 || !iptvService.loading
                    text: iptvService.loading ? root.trUi("loading") : "↻ " + root.trUi("refresh")
                    enabled: !iptvService.loading
                    onClicked: iptvService.refresh()
                    background: Rectangle { radius: 9; color: parent.enabled ? "#E3B35F" : "#64583F" }
                    contentItem: Text {
                        text: parent.text
                        color: "#172033"
                        font.pixelSize: 11
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                Button {
                    id: supportButton
                    text: root.trUi("support") + " ❤️"
                    onClicked: supportDialog.open()
                    background: Rectangle {
                        radius: 9
                        color: supportButton.hovered ? "#F1C96F" : "#E5B65F"
                        border.color: "#FFE39A"
                        border.width: 2
                        Behavior on color { ColorAnimation { duration: 160 } }
                        SequentialAnimation on border.width {
                            loops: Animation.Infinite
                            NumberAnimation { to: 4; duration: 520; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 2; duration: 520; easing.type: Easing.InOutSine }
                        }
                    }
                    contentItem: Row {
                        anchors.centerIn: parent
                        spacing: 5
                        Text {
                            text: root.trUi("support")
                            color: "#172033"
                            font.pixelSize: 10
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            id: supportHeart
                            text: "❤️"
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                            transformOrigin: Item.Center
                            SequentialAnimation on scale {
                                loops: Animation.Infinite
                                NumberAnimation { to: 1.45; duration: 260; easing.type: Easing.OutSine }
                                NumberAnimation { to: 0.92; duration: 220; easing.type: Easing.InSine }
                                PauseAnimation { duration: 140 }
                                NumberAnimation { to: 1.35; duration: 220; easing.type: Easing.OutSine }
                                NumberAnimation { to: 1.0; duration: 360; easing.type: Easing.InOutSine }
                                PauseAnimation { duration: 520 }
                            }
                        }
                    }
                    SequentialAnimation on scale {
                        loops: Animation.Infinite
                        NumberAnimation { to: 1.025; duration: 520; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1.0; duration: 520; easing.type: Easing.InOutSine }
                    }
                }
                Button {
                    text: root.trUi("about")
                    onClicked: aboutDialog.open()
                    background: Rectangle { radius: 9; color: "#142238"; border.color: "#344C6B" }
                    contentItem: Text { text: parent.text; color: "#DCE7F5"; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 9
                TextField {
                    id: searchInput
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    placeholderText: root.trUi("search")
                    color: "#F1F4F9"
                    placeholderTextColor: "#70839D"
                    onTextChanged: iptvService.setSearch(text)
                    background: Rectangle {
                        radius: 10
                        color: searchInput.activeFocus ? "#202228" : "#181818"
                        border.color: searchInput.activeFocus ? "#D93440" : "#343434"
                        border.width: searchInput.activeFocus ? 2 : 1
                        Behavior on color { ColorAnimation { duration: 180 } }
                        Behavior on border.color { ColorAnimation { duration: 180 } }
                    }
                }
                ComboBox {
                    id: countryFilter
                    Layout.preferredWidth: 165
                    Layout.preferredHeight: 44
                    model: [root.trUi("allCountries")].concat(iptvService.countries)
                    onActivated: iptvService.setCountry(currentIndex === 0 ? "" : currentText)
                    background: Rectangle { radius: 9; color: "#171717"; border.color: "#303030" }
                    contentItem: Text { leftPadding: 10; text: countryFilter.displayText; color: "#DCE5F1"; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
                }
                ComboBox {
                    id: languageFilter
                    Layout.preferredWidth: 180
                    Layout.preferredHeight: 44
                    model: root.descriptionLanguageNames
                    currentIndex: Math.max(0, root.descriptionLanguageCodes.indexOf(root.appLanguageCode))
                    onActivated: root.setAppLanguage(root.descriptionLanguageCodes[currentIndex])
                    background: Rectangle { radius: 9; color: "#171717"; border.color: "#333333" }
                    contentItem: Text {
                        leftPadding: 10
                        text: "◎  " + languageFilter.displayText
                        color: "#E7E7E7"
                        font.pixelSize: 10
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                }
            }

            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                clip: true
                contentWidth: categoryChoices.width
                contentHeight: height

                Row {
                    id: categoryChoices
                    width: childrenRect.width
                    height: parent.height
                    spacing: 7

                    Text {
                        text: root.trUi("categories")
                        anchors.verticalCenter: parent.verticalCenter
                        color: "#858585"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    Repeater {
                        model: root.localizedCategoryModel()
                        delegate: Rectangle {
                            width: categoryLabel.implicitWidth + 24
                            height: 30
                            anchors.verticalCenter: parent.verticalCenter
                            radius: 8
                            scale: categoryHover.containsMouse ? 1.06 : 1.0
                            transformOrigin: Item.Center
                            color: root.selectedCategory === modelData.original
                                   ? "#D91622" : "#171717"
                            border.color: root.selectedCategory === modelData.original
                                          ? "#D91622" : "#303030"
                            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 150 } }
                            Behavior on border.color { ColorAnimation { duration: 150 } }

                            Text {
                                id: categoryLabel
                                anchors.centerIn: parent
                                text: modelData.label
                                color: "#F5F5F5"
                                font.pixelSize: 10
                                font.bold: root.selectedCategory === modelData.original
                            }
                            MouseArea {
                                id: categoryHover
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    root.selectedCategory = modelData.original
                                    iptvService.setCategory(root.selectedCategory)
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: root.favoritesMode ? root.trUi("favoritesTitle")
                          : root.selectedLanguage.length > 0
                            ? root.trUi("channelsIn") + root.selectedLanguage
                            : root.trUi("channels")
                    color: "#F1F4F9"
                    font.pixelSize: 16
                    font.bold: true
                }
                Text { text: "(" + iptvService.channels.count + ")"; color: "#879AB2"; font.pixelSize: 11 }
                Item { Layout.fillWidth: true }
                Text { text: root.trUi("updated") + ": " + iptvService.lastUpdated; color: "#71849D"; font.pixelSize: 9 }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 13

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: "#0E1014"
                    border.color: "#272A31"
                    clip: true

                    GridView {
                        id: channelGrid
                        anchors.fill: parent
                        anchors.margins: 8
                        cellWidth: width / Math.max(3, Math.min(8, Math.floor(width / 160)))
                        cellHeight: 92
                        model: iptvService.channels
                        clip: true
                        delegate: Rectangle {
                            width: channelGrid.cellWidth - 8
                            height: channelGrid.cellHeight - 8
                            radius: 10
                            scale: channelHover.containsMouse ? 1.035 : root.selectedChannelId === channelId ? 1.018 : 1.0
                            transformOrigin: Item.Center
                            color: channelHover.containsMouse ? "#25272D" : "#17191D"
                            border.color: root.selectedChannelId === channelId ? "#D93440" : channelHover.containsMouse ? "#C02A35" : "#2B2E35"
                            Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 160 } }
                            Behavior on border.color { ColorAnimation { duration: 160 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 7
                                spacing: 7
                                Rectangle {
                                    width: 42; height: 42; radius: 8
                                    color: "#0B0C0F"
                                    border.color: "#252932"
                                    border.width: 1
                                    Image {
                                        id: channelLogo
                                        anchors.fill: parent
                                        anchors.margins: 5
                                        source: logoUrl
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                        cache: true
                                        visible: status === Image.Ready
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        text: name.length > 0 ? name.substring(0, 1).toUpperCase() : "?"
                                        color: "#E6B65E"
                                        font.pixelSize: 20
                                        font.bold: true
                                        visible: !channelLogo.visible
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text { text: name; color: "#F5F5F5"; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight; Layout.fillWidth: true }
                                    Text { text: country + " · " + root.trCategory(categories.split(", ")[0]); color: "#91A4BD"; font.pixelSize: 9; elide: Text.ElideRight; Layout.fillWidth: true }
                                    Text { text: quality.length ? quality : root.trUi("liveBadge"); color: "#D9AD5A"; font.pixelSize: 8 }
                                }
                                Text {
                                    id: star
                                    text: favorite ? "★" : "☆"
                                    color: favorite ? "#E8B65E" : "#7588A2"
                                    font.pixelSize: 17
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: iptvService.channels.toggleFavorite(channelId)
                                    }
                                }
                            }
                            MouseArea {
                                id: channelHover
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: playChannel({
                                    id: channelId,
                                    name: name,
                                    streamUrl: streamUrl,
                                    streamUrls: streamUrls
                                })
                            }
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: channelGrid.count === 0 && !iptvService.loading
                            text: root.trUi("notFound")
                            color: "#8194AD"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 300
                    Layout.fillHeight: true
                    radius: 12
                    color: "#111318"
                    border.color: "#2A2D34"
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 9
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: root.trUi("nowPlaying"); color: "#E5B45D"; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.3 }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                radius: 5; color: "#542B32"; width: 38; height: 19
                                SequentialAnimation on opacity {
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 0.62; duration: 850; easing.type: Easing.InOutSine }
                                    NumberAnimation { to: 1.0; duration: 850; easing.type: Easing.InOutSine }
                                }
                                Text { anchors.centerIn: parent; text: root.trUi("liveBadge"); color: "#FFB8B8"; font.pixelSize: 8; font.bold: true }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 150
                            radius: 9
                            color: "#03060B"
                            clip: true
                            VideoOutput {
                                id: videoSurface
                                anchors.fill: parent
                                fillMode: VideoOutput.PreserveAspectFit
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: player.playbackState !== MediaPlayer.PlayingState
                                text: "▶"
                                color: "#D9AE5F"
                                font.pixelSize: 43
                                SequentialAnimation on scale {
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 1.12; duration: 900; easing.type: Easing.InOutSine }
                                    NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutSine }
                                }
                            }
                        }
                        Text {
                            text: root.selectedChannelName
                            color: "#F1F4F9"
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: root.playbackInfo
                            color: "#9DADC1"
                            font.pixelSize: 9
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Button {
                                text: player.playbackState === MediaPlayer.PlayingState ? root.trUi("pause") : root.trUi("play")
                                enabled: root.selectedChannelId.length > 0
                                onClicked: player.playbackState === MediaPlayer.PlayingState ? player.pause() : player.play()
                                background: Rectangle { radius: 7; color: parent.enabled ? "#DFAF59" : "#5D563F" }
                                contentItem: Text { text: parent.text; color: "#172033"; font.pixelSize: 9; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            }
                            Button {
                                text: root.trUi("stop")
                                onClicked: { player.stop(); root.playbackInfo = root.trUi("stopped") }
                                background: Rectangle { radius: 7; color: "#1D2D43" }
                                contentItem: Text { text: parent.text; color: "#DCE5F1"; font.pixelSize: 9; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            }
                            Item { Layout.fillWidth: true }
                            CheckBox {
                                id: muteButton
                                text: root.trUi("mute")
                                font.pixelSize: 9
                                palette.windowText: "#C4D0DF"
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: root.trUi("volume"); color: "#91A3BA"; font.pixelSize: 9 }
                            Slider { id: volumeControl; Layout.fillWidth: true; from: 0; to: 1; value: 0.75 }
                        }
                        Button {
                            text: root.trUi("fullscreen")
                            Layout.fillWidth: true
                            onClicked: root.toggleVideoFullscreen()
                            background: Rectangle { radius: 7; color: "#1A2A40"; border.color: "#304763" }
                            contentItem: Text { text: parent.text; color: "#DCE5F1"; font.pixelSize: 9; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 8
                color: "#111D2D"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    Rectangle { width: 6; height: 6; radius: 3; color: iptvService.loading ? "#E5B45B" : "#58C895" }
                    Text {
                        text: iptvService.loading ? root.trUi("loading") : root.trUi("live")
                        color: "#A8B7CA"
                        font.pixelSize: 9
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                    Text { text: "CINOSOFT"; color: "#71859F"; font.pixelSize: 8; font.bold: true; font.letterSpacing: 1 }
                }
            }
        }
    }

    Popup {
        id: sideLanguagePopup
        parent: root
        x: 76
        y: Math.max(70, root.height - 620)
        width: 230
        height: 558
        modal: false
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle {
            radius: 16
            color: "#14161B"
            border.color: "#D93440"
            border.width: 1
        }
        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6
            Text {
                text: root.trUi("allLanguages").toUpperCase()
                Layout.fillWidth: true
                color: "#E7B45D"
                font.pixelSize: 10
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }
            Repeater {
                model: root.descriptionLanguageNames
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 8
                    color: root.appLanguageCode === root.descriptionLanguageCodes[index] ? "#8E101A" : languageItemHover.containsMouse ? "#25272D" : "#1A1C21"
                    border.color: root.appLanguageCode === root.descriptionLanguageCodes[index] ? "#D93440" : "#30333A"
                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        text: modelData
                        color: "#F1F4F9"
                        font.pixelSize: 11
                        verticalAlignment: Text.AlignVCenter
                    }
                    Rectangle {
                        visible: root.appLanguageCode === root.descriptionLanguageCodes[index]
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8
                        height: 8
                        radius: 4
                        color: "#E7B45D"
                    }
                    MouseArea {
                        id: languageItemHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            root.setAppLanguage(root.descriptionLanguageCodes[index], true)
                            sideLanguagePopup.close()
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: fullscreenOverlay
        anchors.fill: parent
        z: 100
        visible: root.playerFullscreen
        color: "#000000"

        VideoOutput {
            id: fullscreenVideoSurface
            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectFit
        }

        MouseArea {
            anchors.fill: parent
            z: 1
            hoverEnabled: true
            onPositionChanged: root.showFullscreenControls()
            onClicked: root.showFullscreenControls()
        }

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 110
            z: 2
            visible: root.fullscreenControlsVisible
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#CC000000" }
                GradientStop { position: 1.0; color: "#00000000" }
            }
        }

        RowLayout {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 28
            z: 3
            visible: root.fullscreenControlsVisible
            Text {
                text: root.selectedChannelName
                color: "#FFFFFF"
                font.pixelSize: 20
                font.bold: true
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: root.playbackInfo
                color: "#C9C9C9"
                font.pixelSize: 12
            }
            Button {
                text: root.trUi("exit") + "  Esc"
                onClicked: root.toggleVideoFullscreen()
                background: Rectangle { radius: 7; color: "#D91622" }
                contentItem: Text {
                    text: parent.text
                    color: "#FFFFFF"
                    font.pixelSize: 12
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 104
            z: 2
            visible: root.fullscreenControlsVisible
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 1.0; color: "#DD000000" }
            }
        }

        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 28
            anchors.rightMargin: 28
            anchors.bottomMargin: 22
            spacing: 14
            z: 3
            visible: root.fullscreenControlsVisible

            Button {
                text: player.playbackState === MediaPlayer.PlayingState ? "Ⅱ" : "▶"
                enabled: root.selectedChannelId.length > 0
                onClicked: player.playbackState === MediaPlayer.PlayingState ? player.pause() : player.play()
                background: Rectangle { radius: 7; color: "#D91622" }
                contentItem: Text {
                    text: parent.text
                    color: "#FFFFFF"
                    font.pixelSize: 16
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Text {
                text: player.playbackState === MediaPlayer.PlayingState ? root.trUi("playing") : root.playbackInfo
                color: "#E5E5E5"
                font.pixelSize: 12
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
            Slider {
                id: fullscreenVolume
                Layout.preferredWidth: 180
                from: 0
                to: 1
                value: 0.75
            }
            CheckBox {
                id: fullscreenMute
                text: root.trUi("mute")
                font.pixelSize: 11
                palette.windowText: "#FFFFFF"
            }
        }
    }

    Timer {
        id: fullscreenControlsTimer
        interval: 3500
        onTriggered: root.fullscreenControlsVisible = false
    }

    Dialog {
        id: supportDialog
        modal: true
        anchors.centerIn: parent
        width: Math.min(root.width - 36, 660)
        height: Math.min(root.height - 36, 500)
        title: root.trUi("support") + " Cinosoft"
        standardButtons: Dialog.Close
        background: Rectangle { radius: 18; color: "#101D2E"; border.color: "#B88945" }
        contentItem: ColumnLayout {
            spacing: 12
            Text {
                text: root.supportIntroText()
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#C4D0DF"
                font.pixelSize: 12
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 10
                    color: "#141414"
                    border.color: "#303030"
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 8
                        Text { text: "Moçambique"; color: "#E9B95F"; font.pixelSize: 14; font.bold: true }
                        Text {
                            Layout.fillWidth: true
                            text: "Millennium BIM\n" + root.trUi("holder") + ": Alcino Rodrigues Mutemba\n" + root.trUi("account") + ": 941721979\n\nM-Pesa: 840460126\nE-Mola: 873022327"
                            color: "#D7E0EC"
                            font.pixelSize: 11
                            lineHeight: 1.4
                            wrapMode: Text.WordWrap
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 10
                    color: "#141414"
                    border.color: "#303030"
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 8
                        Text { text: root.trUi("internationalTransfer"); color: "#E9B95F"; font.pixelSize: 14; font.bold: true }
                        Text {
                            Layout.fillWidth: true
                            text: root.trUi("holder") + ": Alcino Rodrigues Mutemba\nSWIFT: BIMOMZMX\n" + root.trUi("account") + ": 941721979\n" + root.trUi("currency") + ": MZN\nNIB: 000100000094172197957\nNUIB: 202310001758480\nAQUI CONSIGO"
                            color: "#D7E0EC"
                            font.pixelSize: 11
                            lineHeight: 1.4
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 82
                radius: 10
                color: "#141414"
                border.color: "#303030"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 7
                    Text {
                        text: root.trUi("paypalChat")
                        color: "#E9B95F"
                        font.pixelSize: 13
                        font.bold: true
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text {
                            text: "cinosoftmz@gmail.com"
                            color: "#D7E0EC"
                            font.pixelSize: 11
                            Layout.fillWidth: true
                            textFormat: Text.PlainText
                        }
                        Button {
                            text: "PayPal"
                            onClicked: Qt.openUrlExternally("https://www.paypal.com/cgi-bin/webscr?cmd=_donations&business=cinosoftmz%40gmail.com&item_name=Apoio%20CinoTV%20Gigante&currency_code=USD")
                            background: Rectangle { radius: 7; color: "#1677B8" }
                            contentItem: Text {
                                text: parent.text
                                color: "#FFFFFF"
                                font.pixelSize: 10
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                        Button {
                            text: root.trUi("chat")
                            onClicked: Qt.openUrlExternally("mailto:cinosoftmz@gmail.com?subject=CinoTV%20Gigante")
                            background: Rectangle { radius: 7; color: "#2C5A78"; border.color: "#4E7898" }
                            contentItem: Text {
                                text: parent.text
                                color: "#FFFFFF"
                                font.pixelSize: 10
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }
            }
        }
    }

    // Descrição completa do projeto.
    Dialog {
        id: aboutDialog
        modal: true
        anchors.centerIn: parent
        width: Math.min(root.width - 36, 760)
        height: Math.min(root.height - 36, 700)
        title: root.trUi("aboutTitle")
        standardButtons: Dialog.Close
        background: Rectangle { radius: 18; color: "#101D2E"; border.color: "#B88945" }
        contentItem: ColumnLayout {
            spacing: 12
            RowLayout {
                Layout.fillWidth: true
                Text { text: "CINOSOFT  •  " + root.trUi("footer"); color: "#E9B95F"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.2 }
                Item { Layout.fillWidth: true }
            }
            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentHeight: descriptionColumn.implicitHeight
                Column {
                    id: descriptionColumn
                    width: parent.width
                    spacing: 12
                    Text { text: root.worldTitleText(); color: "#F5F7FB"; font.pixelSize: 25; font.bold: true }
                    Text { text: root.localizedDescription(); width: parent.width; wrapMode: Text.WordWrap; color: "#C4D0DF"; font.pixelSize: 12; lineHeight: 1.35 }
                }
            }
        }
    }

    Shortcut {
        sequence: "F11"
        onActivated: root.toggleVideoFullscreen()
    }
    Shortcut {
        sequence: "Ctrl+F"
        onActivated: searchInput.forceActiveFocus()
    }
    Shortcut {
        sequence: "Escape"
        onActivated: {
            if (root.playerFullscreen)
                root.toggleVideoFullscreen()
            else if (root.visibility === Window.FullScreen)
                root.visibility = Window.Windowed
        }
    }

    Connections {
        target: iptvService
        function onCatalogReady() {
            root.playFirstChannel()
        }
    }

    Connections {
        target: iptvService.channels
        function onCountChanged() {
            root.playFirstChannel()
        }
    }

    Component.onCompleted: {
        var savedLanguage = appSettings.savedAppLanguage
        root.setAppLanguage(savedLanguage)
        root.selectedChannelName = root.trUi("live")
        root.playbackInfo = root.trUi("preparing")
        iptvService.setLanguage(root.selectedLanguage)
        iptvService.refresh()
    }
}
