import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick

import qs.src
import qs.src.components

Rectangle {
    id: weather

    // Configuration
    property real latitude: 48.8566
    property real longitude: 2.3522
    property int refreshInterval: 15 * 60 * 1000

    // Weather data
    property string temperature: "--"
    property int weatherCode: -1
    property bool isDay: true
    property var forecast: []
    property bool forecastError: false

    readonly property real rangeMin: forecast.length
        ? Math.min(...forecast.map(day => day.low)) : 0

    readonly property real rangeMax: forecast.length
        ? Math.max(...forecast.map(day => day.high)) : 1

    readonly property real rangeSpan: Math.max(1, rangeMax - rangeMin)

    width: 40
    height: 52
    radius: width / 2

    color: mouse.containsMouse || weatherPopup.visible
        ? "#26ffffff"
        : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    function weatherIcon(code, daytime) {
        if (code === 0)
            return daytime ? "sun" : "moon"

        if (code === 1 || code === 2)
            return daytime ? "cloud-sun" : "cloud-moon"

        if (code === 3)
            return "cloud"

        if (code === 45 || code === 48)
            return "cloud-fog"

        if ((code >= 71 && code <= 77)
            || code === 85 || code === 86)
            return "cloud-snow"

        if (code >= 95 && code <= 99)
            return "cloud-lightning"

        if (code >= 51 && code <= 82)
            return "cloud-rain"

        return "cloud"
    }

    function weatherDescription(code) {
        if (code === 0) return "Clear"
        if (code === 1 || code === 2) return "Partly cloudy"
        if (code === 3) return "Overcast"
        if (code === 45 || code === 48) return "Fog"
        if (code >= 95 && code <= 99) return "Thunderstorms"
        if ((code >= 71 && code <= 77) || code === 85 || code === 86)
            return "Snow"
        if (code >= 51 && code <= 57) return "Drizzle"
        if (code >= 61 && code <= 82) return "Rain"
        return "Unavailable"
    }

    function dayLabel(isoDate) {
        const parts = isoDate.split("-")
        const date = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]))
        return Qt.formatDate(date, "ddd")
    }

    Process {
        id: weatherRequest

        command: [
            "curl",
            "-fsS",
            "--max-time", "15",
            "https://api.open-meteo.com/v1/forecast"
                + "?latitude=" + weather.latitude
                + "&longitude=" + weather.longitude
                + "&current=temperature_2m,weather_code,is_day"
                + "&daily=weather_code,temperature_2m_max,temperature_2m_min"
                + "&timezone=auto"
                + "&forecast_days=5"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const response = JSON.parse(text)
                    const current = response.current
                    const daily = response.daily

                    if (!current || !daily
                        || !Number.isFinite(current.temperature_2m))
                        throw new Error("Missing weather data")

                    const days = []

                    for (let i = 0; i < daily.time.length; i++) {
                        const low = daily.temperature_2m_min[i]
                        const high = daily.temperature_2m_max[i]

                        if (!Number.isFinite(low) || !Number.isFinite(high))
                            continue

                        days.push({
                            date: daily.time[i],
                            today: i === 0,
                            low: low,
                            high: high,
                            code: daily.weather_code[i]
                        })
                    }

                    if (days.length === 0)
                        throw new Error("Missing daily temperatures")

                    weather.temperature = Math.round(current.temperature_2m) + "°"
                    weather.weatherCode = current.weather_code
                    weather.isDay = current.is_day === 1
                    weather.forecast = days
                    weather.forecastError = false
                } catch (error) {
                    weather.forecastError = true
                    console.warn("Weather update failed:", error)
                }
            }
        }
    }

    Timer {
        interval: weather.refreshInterval
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: weatherRequest.running = true
    }

    Column {
        anchors.centerIn: parent
        spacing: 2

        Image {
            anchors.horizontalCenter: parent.horizontalCenter

            width: 24
            height: 24

            source: Qt.resolvedUrl(
                "../../icons/weather/"
                + weather.weatherIcon(weather.weatherCode, weather.isDay)
                + ".svg"
            )

            fillMode: Image.PreserveAspectFit
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            text: weather.temperature
            color: "#cdd6f4"
            font.pixelSize: 14
            font.bold: true
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (!weatherPopup.visible && !weatherRequest.running)
                weatherRequest.running = true

            weatherPopup.toggle()
        }
    }

    AppletPopup {
        id: weatherPopup

        anchorItem: weather
        popupWidth: 320

        body: [
            Row {
                width: parent.width
                spacing: Theme.spacing

                Column {
                    width: parent.width - 56 - parent.spacing
                    spacing: 4

                    Text {
                        text: "Current weather"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Text {
                        text: weather.temperature === "--"
                            ? "--" : weather.temperature + "C"
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: 28
                        font.bold: true
                    }

                    Text {
                        text: weather.weatherDescription(weather.weatherCode)
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                    }
                }

                Image {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 56
                    height: width
                    source: Qt.resolvedUrl("../../icons/weather/"
                        + weather.weatherIcon(weather.weatherCode, weather.isDay)
                        + ".svg")
                    fillMode: Image.PreserveAspectFit

                    sourceSize.width: 112
                    sourceSize.height: 112

                    smooth: true
                    mipmap: true
                }
            },

            Rectangle {
                width: parent.width
                height: Theme.borderWidth
                color: Theme.borderColor
            },

            Text {
                text: "5-day forecast"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true
            },

            Text {
                width: parent.width
                visible: weather.forecast.length === 0
                text: weather.forecastError
                    ? "Forecast unavailable"
                    : "Loading forecast…"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            },

            Column {
                id: forecastColumn
                width: parent.width
                spacing: Theme.spacing

                Repeater {
                    model: weather.forecast

                    delegate: Row {
                        id: forecastRow

                        required property var modelData

                        width: forecastColumn.width
                        height: 30
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 44
                            text: forecastRow.modelData.today
                                ? "Today" : weather.dayLabel(forecastRow.modelData.date)
                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            elide: Text.ElideRight
                        }

                        Image {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24
                            height: width
                            source: Qt.resolvedUrl("../../icons/weather/"
                                + weather.weatherIcon(forecastRow.modelData.code, true)
                                + ".svg")
                            fillMode: Image.PreserveAspectFit
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 32
                            horizontalAlignment: Text.AlignRight
                            text: Math.round(forecastRow.modelData.low) + "°"
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        Rectangle {
                            id: rangeTrack
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(0, parent.width - 44 - 24 - 64 - parent.spacing * 4)
                            height: 5
                            radius: height / 2
                            color: Theme.surface

                            Rectangle {
                                x: rangeTrack.width * (forecastRow.modelData.low
                                    - weather.rangeMin) / weather.rangeSpan
                                width: Math.max(0, Math.min(rangeTrack.width - x,
                                    Math.max(2, rangeTrack.width
                                        * (forecastRow.modelData.high
                                            - forecastRow.modelData.low)
                                        / weather.rangeSpan)))
                                height: parent.height
                                radius: height / 2
                                color: Theme.accent
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 32
                            horizontalAlignment: Text.AlignRight
                            text: Math.round(forecastRow.modelData.high) + "°"
                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }
            },

            Text {
                width: parent.width
                visible: weather.forecastError && weather.forecast.length > 0
                text: "Update failed — showing last available forecast"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                wrapMode: Text.Wrap
            },

            Text {
                text: "Powered by Open-Meteo"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }
        ]
    }
}
