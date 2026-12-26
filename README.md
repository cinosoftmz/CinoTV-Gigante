# CinoTV Gigante 2.2.0 — Cinosoft

Projeto Windows 10/11 em Qt Quick/QML + C++17, com catálogo público IPTV-org, player multimédia, apoio voluntário e apresentação multilíngue com leitura em voz alta.

## Novidades desta versão

- Interface redesenhada em estilo streaming/cinematográfico, com grelha responsiva melhor aproveitada em monitores grandes.
- Novo logotipo vetorial com a letra C integrada numa televisão.
- Logotipo vetorial CinoTV integrado no cabeçalho.
- Resumo compacto do projeto no canto inferior esquerdo; a descrição completa e as traduções ficam na janela “Sobre o CinoTV”.
- Botão “Apoiar ❤️” abre os dados de apoio voluntário; os números bancários e de carteiras móveis não aparecem diretamente na página inicial.
- Descrição do projeto disponível em português, inglês, espanhol, francês, italiano, japonês, chinês simplificado, russo, alemão, árabe, hindi, coreano e suaíli.
- Layout de streaming escuro e cinematográfico.
- Catálogo IPTV-org, pesquisa, filtros, favoritos, player e entrada direta.
- Abre diretamente na grelha com todos os canais. A ordenação mostra primeiro canais em português do Brasil, Portugal, Moçambique, Angola e Cabo Verde, depois outros canais em português, espanhol, inglês, francês e os restantes idiomas por ordem alfabética. O seletor permite filtrar por idioma.
- Filtros de categoria em etiquetas horizontais e interface escura simplificada, com o catálogo e o player em primeiro plano.
- Ecrã inteiro mostra apenas o vídeo, com controlos discretos que ocultam automaticamente. F11 ou Esc regressa à janela do catálogo.

## Apoio voluntário

O apoio apresentado na página inicial é voluntário e destinado ao desenvolvimento de tecnologias com a Cinosoft. Não representa uma subscrição, taxa de acesso ou garantia de benefício. Os dados de pagamento exibidos são os fornecidos pelo autor do projeto.

## Descrição multilíngue

As traduções estão incluídas na aplicação e podem ser consultadas na janela “Sobre o CinoTV”. A narração por voz não está disponível na interface atual.

## Abrir no Qt Creator

1. Abre o `CMakeLists.txt` desta pasta no Qt Creator.
2. Seleciona o kit Desktop MinGW compatível com a tua instalação Qt e deixa o CMake configurar o projeto.
3. Compila e executa `CinoTVGigante`.

## Gerar o instalador EXE

O diretório `dist\CinoTVGigante-Updated` contém o executável Release e as DLLs, plugins Qt e runtimes necessários. Para criar um único ficheiro instalador:

1. Abre `installer\CinoTVGigante.iss` no Inno Setup Compiler.
2. Clica em **Compile**.
3. O instalador atualizado será criado em `dist\CinoTVGigante-Setup-2.2.0-Atualizado.exe`.

Esse ficheiro é o instalador único para distribuir. Depois de instalado, o programa usa vários ficheiros de suporte Qt na pasta da aplicação; não é um executável portátil isolado sem DLLs.

## Requisitos

- Qt 6.5 ou superior.
- Componentes Qt: Quick, QuickControls2, Multimedia e Network.
- CMake 3.21 ou superior.
- Kit Desktop MinGW correspondente à versão Qt instalada.
- Internet para atualizar o catálogo e aceder aos streams.

O Qt SQL não é usado.

## Catálogo IPTV-org

Endpoints públicos consultados:

- https://iptv-org.github.io/api/channels.json
- https://iptv-org.github.io/api/feeds.json
- https://iptv-org.github.io/api/streams.json
- https://iptv-org.github.io/api/logos.json
- https://iptv-org.github.io/api/guides.json
- https://iptv-org.github.io/api/countries.json
- https://iptv-org.github.io/api/categories.json
- https://iptv-org.github.io/api/languages.json

A existência de um canal/URL no catálogo não garante que a transmissão esteja online, que seja acessível em todas as regiões ou que o backend multimédia a consiga reproduzir. Streams que exigem cabeçalhos HTTP personalizados ainda podem falhar no player direto.

## Estrutura do projeto

```text
CinoTV_Gigante/
├── CMakeLists.txt
├── README.md
├── PROJECT_STATUS.txt
├── src/
│   ├── main.cpp
│   ├── channelmodel.h / channelmodel.cpp
│   ├── iptvservice.h / iptvservice.cpp
│   ├── paymentservice.h / paymentservice.cpp
│   └── speechservice.h / speechservice.cpp
├── qml/Main.qml
├── qml/cinotv-logo.svg
```

## Validação

O `qmllint` do Qt 6.12.1 analisou o QML sem erros de sintaxe; apresentou avisos de lint, incluindo avisos de layout e acessos não qualificados. A compilação pelo CMake Tools do VS Code não pôde ser concluída porque a extensão não conseguiu configurar o projeto. A reprodução multimédia e as vozes SAPI não foram testadas nesta execução.

Versão: 2.2.0  
Marca: Cinosoft  
Tecnologia: Qt Quick / QML / C++17 / CMake / Windows SAPI TTS  
Modo atual: acesso gratuito; apoio voluntário manual, sem processamento de pagamentos na aplicação
