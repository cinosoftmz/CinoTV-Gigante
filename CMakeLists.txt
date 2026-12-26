cmake_minimum_required(VERSION 3.21)
project(CinoTVGigante VERSION 2.2.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS
    Quick
    QuickControls2
    Multimedia
    Network
)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(CinoTVGigante
    src/main.cpp
    src/channelmodel.h
    src/channelmodel.cpp
    src/iptvservice.h
    src/iptvservice.cpp
    src/paymentservice.h
    src/paymentservice.cpp
    src/speechservice.h
    src/speechservice.cpp
)

if(WIN32)
    target_sources(CinoTVGigante PRIVATE assets/cinotv-logo.rc)
endif()

qt_add_qml_module(CinoTVGigante
    URI CinoTV
    VERSION 1.0
    QML_FILES
        qml/Main.qml
    RESOURCES
        qml/cinotv-logo.svg
)

target_link_libraries(CinoTVGigante PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Multimedia
    Qt6::Network
)

if(WIN32)
    set_target_properties(CinoTVGigante PROPERTIES
        WIN32_EXECUTABLE TRUE
    )
endif()

if(APPLE)
    set_target_properties(CinoTVGigante PROPERTIES
        MACOSX_BUNDLE TRUE
        MACOSX_BUNDLE_BUNDLE_NAME "CinoTV Gigante"
        MACOSX_BUNDLE_BUNDLE_VERSION "2.2.0"
        MACOSX_BUNDLE_SHORT_VERSION_STRING "2.2.0"
        MACOSX_BUNDLE_GUI_IDENTIFIER "com.cinosoft.cinotvgigante"
    )
endif()

if(ANDROID)
    set_target_properties(CinoTVGigante PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/android"
        QT_ANDROID_TARGET_SDK_VERSION "35"
        QT_ANDROID_MIN_SDK_VERSION "28"
    )
    if(COMMAND qt_add_android_apk)
        qt_add_android_apk(CinoTVGigante-apk CinoTVGigante)
    endif()
endif()
