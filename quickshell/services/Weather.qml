pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Current weather from wttr.in (no API key; location from the request's IP,
// which is all it learns). Fetched when the dashboard opens and the last
// update is older than 30 minutes.
Singleton {
    id: root

    property bool ready: false
    property bool failed: false
    property int temp: 0
    property int feels: 0
    property int high: 0
    property int low: 0
    property int humidity: 0
    property int wind: 0 // km/h
    property int code: 0 // wttr.in / WWO weather code
    property string desc: ""
    property string area: ""
    property real fetched: 0
    property var hourly: [] // next six 3-hour slots: [{ hour, temp, code }]

    function refresh() {
        if (ready && Date.now() - fetched < 30 * 60 * 1000)
            return;
        proc.running = true;
    }
    // Material Symbols name for a WWO weather code.
    function icon(code, night) {
        if (code === 113) return night ? "bedtime" : "sunny";
        if (code === 116) return night ? "partly_cloudy_night" : "partly_cloudy_day";
        if ([119, 122].includes(code)) return "cloud";
        if ([143, 149, 248, 260].includes(code)) return "foggy";
        if ([200, 386, 389, 392, 395].includes(code)) return "thunderstorm";
        if ([179, 227, 230, 323, 326, 329, 332, 335, 338, 368, 371].includes(code)) return "weather_snowy";
        if ([182, 185, 281, 284, 311, 314, 317, 320, 350, 362, 365, 374, 377].includes(code)) return "weather_mix";
        return "rainy"; // rain and drizzle
    }

    Process {
        id: proc
        command: ["curl", "-sf", "--max-time", "10", "https://wttr.in/?format=j1"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    const c = d.current_condition[0];
                    const t = d.weather[0];
                    root.temp = Number(c.temp_C);
                    root.feels = Number(c.FeelsLikeC);
                    root.humidity = Number(c.humidity);
                    root.wind = Number(c.windspeedKmph);
                    root.code = Number(c.weatherCode);
                    root.desc = c.weatherDesc[0].value.trim();
                    root.high = Number(t.maxtempC);
                    root.low = Number(t.mintempC);
                    root.area = d.nearest_area[0].areaName[0].value;
                    const now = new Date().getHours() * 100;
                    // Qt's JS engine has no flatMap.
                    const slots = d.weather.slice(0, 2).reduce((all, w, day) => all.concat(w.hourly.map(h => ({ at: day * 2400 + Number(h.time), temp: Number(h.tempC), code: Number(h.weatherCode) }))), []);
                    root.hourly = slots.filter(x => x.at > now).slice(0, 6).map(x => ({ hour: x.at % 2400 / 100, temp: x.temp, code: x.code }));
                    root.fetched = Date.now();
                    root.ready = true;
                    root.failed = false;
                } catch (e) {
                    console.warn(`Weather: unreadable wttr.in reply: ${e}`);
                    root.failed = true;
                }
            }
        }
        onExited: code => {
            if (code !== 0)
                root.failed = true;
        }
    }
}
