import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick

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

    width: 40
    height: 52
    radius: width / 2

    color: mouse.containsMouse
        ? "#26ffffff"
        : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    function weatherIcon(code) {
        if (code === 0)
            return isDay ? "sun" : "moon"

        if (code === 1 || code === 2)
            return isDay ? "cloud-sun" : "cloud-moon"

        if (code === 3)
            return "cloud"

        if (code === 45 || code === 48)
            return "cloud-fog"

        if ((code >= 71 && code <= 77)
            || code === 85 || code === 86)
            return "cloud-snow"

        if (code >= 95)
            return "cloud-lightning"

        if (code >= 51 && code <= 82)
            return "cloud-rain"

        return "cloud"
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
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    let data = JSON.parse(text).current

                    weather.temperature =
                        Math.round(data.temperature_2m) + "°"

                    weather.weatherCode = data.weather_code
                    weather.isDay = data.is_day === 1
                } catch (error) {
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
                + weather.weatherIcon(weather.weatherCode)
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

        onClicked: weatherRequest.running = true
    }
}