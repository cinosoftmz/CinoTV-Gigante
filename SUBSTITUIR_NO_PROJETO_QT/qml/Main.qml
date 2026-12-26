import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia

ApplicationWindow {
    id: root
    width: 1480
    height: 920
    minimumWidth: 1120
    minimumHeight: 720
    visible: true
    title: "CinoTV Gigante | Cinosoft"
    color: "#090909"

    property string activeSection: "Todos os canais"
    property string selectedChannelName: "A ligar..."
    property string selectedChannelId: ""
    property string playbackInfo: "A preparar a televisão..."
    property bool favoritesMode: false
    property string selectedCategory: ""
    property string selectedLanguage: "Português"
    property bool playerFullscreen: false
    property bool fullscreenControlsVisible: true
    property int visibilityBeforeFullscreen: Window.Windowed
    property var playbackCandidates: []
    property int playbackCandidateIndex: 0
    property string salesDescription: "O CinoTV Gigante reúne canais ao vivo num lugar simples e direto. Explore notícias, desporto, entretenimento, cultura e canais de todo o mundo.\n\nEscolha um canal na grelha e comece a assistir. Pode pesquisar por nome, selecionar um país ou uma categoria e guardar os seus canais favoritos.\n\nA disponibilidade pode variar conforme a ligação à Internet e a transmissão de origem. CinoTV Gigante — televisão sem fronteiras, desenvolvida pela Cinosoft."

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
        root.playbackInfo = "A ligar a " + channel.name + "..."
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
                root.playbackInfo = "Este canal não está disponível neste momento."
        }
        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.LoadingMedia)
                root.playbackInfo = "A preparar a transmissão…"
            else if (mediaStatus === MediaPlayer.BufferingMedia)
                root.playbackInfo = "A carregar dados da transmissão…"
            else if (mediaStatus === MediaPlayer.BufferedMedia)
                root.playbackInfo = "Transmissão preparada."
            else if (mediaStatus === MediaPlayer.StalledMedia)
                root.playbackInfo = "A transmissão parou temporariamente."
            else if (mediaStatus === MediaPlayer.InvalidMedia)
                if (!root.playNextCandidate())
                    root.playbackInfo = "Este canal não está disponível neste momento."
            else if (mediaStatus === MediaPlayer.EndOfMedia)
                root.playbackInfo = "A transmissão terminou."
        }
        onPlayingChanged: {
            if (playing)
                root.playbackInfo = "EM DIRETO"
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#171717" }
            GradientStop { position: 0.48; color: "#0D0D0D" }
            GradientStop { position: 1.0; color: "#080808" }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.preferredWidth: 226
            Layout.fillHeight: true
            color: "#080808"
            border.color: "#202020"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 19
                spacing: 20

                RowLayout {
                    spacing: 10
                    Rectangle {
                        width: 43
                        height: 43
                        radius: 13
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#F4C875" }
                            GradientStop { position: 1; color: "#C98732" }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: "C"
                            color: "#172033"
                            font.pixelSize: 26
                            font.bold: true
                        }
                    }
                    Column {
                        spacing: 0
                        Text { text: "CinoTV"; color: "#F5F7FB"; font.pixelSize: 22; font.bold: true }
                        Text { text: "G I G A N T E"; color: "#91A1B8"; font.pixelSize: 9; font.letterSpacing: 2 }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#1B2A40" }

                Text {
                    text: "EXPLORAR"
                    color: "#657891"
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.5
                }

                Repeater {
                    model: [
                        {title: "Início", symbol: "⌂"},
                        {title: "Todos os canais", symbol: "▤"},
                        {title: "Favoritos", symbol: "☆"},
                        {title: "Sobre o CinoTV", symbol: "ⓘ"}
                    ]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        height: 43
                        radius: 10
                        color: root.activeSection === modelData.title ? "#2A1416" : navHover.containsMouse ? "#171717" : "transparent"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            spacing: 12
                            Text {
                                text: modelData.symbol
                                color: root.activeSection === modelData.title ? "#E50914" : "#8DA0B9"
                                font.pixelSize: 20
                            }
                            Text {
                                text: modelData.title
                                color: root.activeSection === modelData.title ? "#F4F7FC" : "#AAB8CA"
                                font.pixelSize: 12
                                font.bold: root.activeSection === modelData.title
                            }
                        }
                        MouseArea {
                            id: navHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData.title === "Sobre o CinoTV") {
                                    aboutDialog.open()
                                } else {
                                    root.activeSection = modelData.title
                                    root.favoritesMode = modelData.title === "Favoritos"
                                    iptvService.channels.setFavoritesOnly(root.favoritesMode)
                                }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    radius: 12
                    color: "#111E30"
                    border.color: "#263A55"
                    implicitHeight: 116
                    Column {
                        anchors.fill: parent
                        anchors.margins: 13
                        spacing: 7
                        Text { text: "CINOSOFT"; color: "#E7B45B"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.4 }
                        Text { text: "Televisão sem fronteiras."; color: "#E3EAF4"; font.pixelSize: 12; wrapMode: Text.WordWrap }
                        Text { text: "Televisão ao vivo"; color: "#7F93AD"; font.pixelSize: 10 }
                    }
                }
                Text { text: "CinoTV 2.2.0"; color: "#52647B"; font.pixelSize: 9 }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 23
            spacing: 15

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 3
                    Text {
                        text: root.activeSection === "Início" ? "A tua televisão, num só lugar." : root.activeSection
                        color: "#F2F5FA"
                        font.pixelSize: 24
                        font.bold: true
                    }
                    Text {
                        text: "Canais ao vivo em um só lugar"
                        color: "#8395AE"
                        font.pixelSize: 11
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
                            width: 7; height: 7; radius: 4
                            color: iptvService.loading && iptvService.channels.count === 0
                                   ? "#E7B458" : "#57C995"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: iptvService.loading && iptvService.channels.count === 0
                                  ? "A carregar" : "TV ao vivo"
                            color: "#C8D4E4"
                            font.pixelSize: 10
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
                Button {
                    visible: iptvService.channels.count === 0 || !iptvService.loading
                    text: iptvService.loading ? "A carregar canais…" : "↻ Atualizar"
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
                    text: "Sobre o CinoTV"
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
                    placeholderText: "Pesquisar canal, país ou categoria…"
                    color: "#F1F4F9"
                    placeholderTextColor: "#70839D"
                    onTextChanged: iptvService.setSearch(text)
                    background: Rectangle { radius: 9; color: "#171717"; border.color: "#303030" }
                }
                ComboBox {
                    id: countryFilter
                    Layout.preferredWidth: 165
                    model: ["Todos"].concat(iptvService.countries)
                    onActivated: iptvService.setCountry(currentText === "Todos" ? "" : currentText)
                    background: Rectangle { radius: 9; color: "#171717"; border.color: "#303030" }
                    contentItem: Text { leftPadding: 10; text: countryFilter.displayText; color: "#DCE5F1"; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
                }
                ComboBox {
                    id: languageFilter
                    Layout.preferredWidth: 180
                    model: ["Todos os idiomas"].concat(iptvService.languages)
                    currentIndex: Math.max(0, iptvService.languages.indexOf(root.selectedLanguage) + 1)
                    onActivated: {
                        root.selectedLanguage = currentIndex === 0 ? "" : currentText
                        iptvService.setLanguage(root.selectedLanguage)
                    }
                    background: Rectangle { radius: 9; color: "#171717"; border.color: "#333333" }
                    contentItem: Text {
                        leftPadding: 10
                        text: languageFilter.displayText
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
                        text: "CATEGORIAS"
                        anchors.verticalCenter: parent.verticalCenter
                        color: "#858585"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    Repeater {
                        model: ["Todas"].concat(iptvService.categories)
                        delegate: Rectangle {
                            width: categoryLabel.implicitWidth + 24
                            height: 30
                            anchors.verticalCenter: parent.verticalCenter
                            radius: 8
                            color: root.selectedCategory === (modelData === "Todas" ? "" : modelData)
                                   ? "#D91622" : "#171717"
                            border.color: root.selectedCategory === (modelData === "Todas" ? "" : modelData)
                                          ? "#D91622" : "#303030"

                            Text {
                                id: categoryLabel
                                anchors.centerIn: parent
                                text: modelData
                                color: "#F5F5F5"
                                font.pixelSize: 10
                                font.bold: root.selectedCategory === (modelData === "Todas" ? "" : modelData)
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    root.selectedCategory = modelData === "Todas" ? "" : modelData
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
                    text: root.favoritesMode ? "Os teus favoritos"
                          : root.selectedLanguage.length > 0
                            ? "Canais em " + root.selectedLanguage
                            : "Todos os canais"
                    color: "#F1F4F9"
                    font.pixelSize: 16
                    font.bold: true
                }
                Text { text: "(" + iptvService.channels.count + ")"; color: "#879AB2"; font.pixelSize: 11 }
                Item { Layout.fillWidth: true }
                Text { text: "Atualizado: " + iptvService.lastUpdated; color: "#71849D"; font.pixelSize: 9 }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 13

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 13
                    color: "#101010"
                    border.color: "#242424"
                    clip: true

                    GridView {
                        id: channelGrid
                        anchors.fill: parent
                        anchors.margins: 11
                        cellWidth: Math.max(180, width / 3)
                        cellHeight: 94
                        model: iptvService.channels
                        clip: true
                        delegate: Rectangle {
                            width: channelGrid.cellWidth - 8
                            height: channelGrid.cellHeight - 8
                            radius: 10
                            color: channelHover.containsMouse ? "#252525" : "#171717"
                            border.color: channelHover.containsMouse ? "#E50914" : "#2B2B2B"

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 9
                                spacing: 9
                                Rectangle {
                                    width: 48; height: 48; radius: 9
                                    color: "#101010"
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
                                    Text { text: country + " · " + categories.split(", ")[0]; color: "#91A4BD"; font.pixelSize: 9; elide: Text.ElideRight; Layout.fillWidth: true }
                                    Text { text: quality.length ? quality : "AO VIVO"; color: "#D9AD5A"; font.pixelSize: 8 }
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
                            text: "Não foram encontrados canais com estes filtros.\nTenta limpar a pesquisa ou atualizar o catálogo."
                            color: "#8194AD"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 305
                    Layout.fillHeight: true
                    radius: 13
                    color: "#121212"
                    border.color: "#2B2B2B"
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 9
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "A REPRODUZIR"; color: "#E5B45D"; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.3 }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                radius: 5; color: "#542B32"; width: 38; height: 19
                                Text { anchors.centerIn: parent; text: "LIVE"; color: "#FFB8B8"; font.pixelSize: 8; font.bold: true }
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
                                text: player.playbackState === MediaPlayer.PlayingState ? "Pausar" : "Reproduzir"
                                enabled: root.selectedChannelId.length > 0
                                onClicked: player.playbackState === MediaPlayer.PlayingState ? player.pause() : player.play()
                                background: Rectangle { radius: 7; color: parent.enabled ? "#DFAF59" : "#5D563F" }
                                contentItem: Text { text: parent.text; color: "#172033"; font.pixelSize: 9; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            }
                            Button {
                                text: "Parar"
                                onClicked: { player.stop(); root.playbackInfo = "Reprodução parada." }
                                background: Rectangle { radius: 7; color: "#1D2D43" }
                                contentItem: Text { text: parent.text; color: "#DCE5F1"; font.pixelSize: 9; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            }
                            Item { Layout.fillWidth: true }
                            CheckBox {
                                id: muteButton
                                text: "Mudo"
                                font.pixelSize: 9
                                palette.windowText: "#C4D0DF"
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Volume"; color: "#91A3BA"; font.pixelSize: 9 }
                            Slider { id: volumeControl; Layout.fillWidth: true; from: 0; to: 1; value: 0.75 }
                        }
                        Button {
                            text: "Ecrã inteiro (F11)"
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
                    Text { text: iptvService.status; color: "#A8B7CA"; font.pixelSize: 9; Layout.fillWidth: true; elide: Text.ElideRight }
                    Text { text: "CINOSOFT"; color: "#71859F"; font.pixelSize: 8; font.bold: true; font.letterSpacing: 1 }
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
                text: "Sair  Esc"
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
                text: player.playbackState === MediaPlayer.PlayingState ? "A reproduzir" : root.playbackInfo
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
                text: "Mudo"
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

    // Descrição comercial acessível, com leitura em voz alta pelo serviço TTS do Windows.
    Dialog {
        id: aboutDialog
        modal: true
        anchors.centerIn: parent
        width: Math.min(root.width - 36, 760)
        height: Math.min(root.height - 36, 700)
        title: "Conheça o CinoTV Gigante"
        standardButtons: Dialog.Close
        background: Rectangle { radius: 18; color: "#101D2E"; border.color: "#B88945" }
        contentItem: ColumnLayout {
            spacing: 12
            RowLayout {
                Layout.fillWidth: true
                Text { text: "CINOSOFT  •  TELEVISÃO SEM FRONTEIRAS"; color: "#E9B95F"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.2 }
                Item { Layout.fillWidth: true }
                Button {
                    text: speechService.speaking ? "■ Parar áudio" : "▶ Ouvir descrição"
                    onClicked: speechService.speaking ? speechService.stop() : speechService.speak(root.salesDescription)
                    background: Rectangle { radius: 8; color: speechService.speaking ? "#63343A" : "#E5B65F" }
                    contentItem: Text { text: parent.text; color: speechService.speaking ? "#FFFFFF" : "#172033"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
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
                    Text { text: "O mundo em transmissão."; color: "#F5F7FB"; font.pixelSize: 25; font.bold: true }
                    Text { text: root.salesDescription; width: parent.width; wrapMode: Text.WordWrap; color: "#C4D0DF"; font.pixelSize: 12; lineHeight: 1.35 }
                }
            }
            Text { text: speechService.status; color: "#8296B0"; font.pixelSize: 9; Layout.fillWidth: true; wrapMode: Text.WordWrap }
        }
        onClosed: speechService.stop()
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
        iptvService.setLanguage(root.selectedLanguage)
        iptvService.refresh()
    }
    Component.onDestruction: speechService.stop()
}
