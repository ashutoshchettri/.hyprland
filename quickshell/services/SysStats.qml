pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// System monitor data from scripts/sysstats.sh, polled only while the panel is open.
Singleton {
    id: root

    property real cpu: 0
    property real temp: 0 // °C, CPU package
    property real memUsed: 0
    property real memTotal: 0
    property real swapUsed: 0
    property real swapTotal: 0
    property real diskUsed: 0
    property real diskTotal: 0
    property real rxRate: 0 // bytes/s
    property real txRate: 0
    property real uptime: 0 // s
    property var procs: [] // top 5 by live CPU: [{ cpu, mem, name }]
    property var lastTicks: ({}) // pid -> CPU ticks at the previous sample
    // Previous counters, kept across opens so the first sample already has a delta.
    property var last: null

    Timer {
        interval: 2000
        repeat: true
        triggeredOnStart: true
        running: Visibility.dashboard && Visibility.dashTab === "system"
        onTriggered: proc.running = true
    }
    Process {
        id: proc
        command: [Quickshell.shellPath("scripts/sysstats.sh")]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    function parse(text) {
        const now = Date.now();
        const prevTime = root.last?.time; // read before root.last is replaced below
        const kv = {};
        const pids = []; // [pid, ticks, rssPages, name]
        for (const line of text.trim().split("\n")) {
            const f = line.trim().split(/\s+/);
            if (f[0] === "p")
                pids.push([f[1], Number(f[2]), Number(f[3]), f.slice(4).join(" ")]);
            else
                kv[f[0]] = f.slice(1).map(Number);
        }

        const t = kv.cpu ?? [];
        const idle = t[3] + t[4];
        const total = t.reduce((a, b) => a + b, 0);
        const net = kv.net ?? [0, 0];
        if (root.last) {
            if (total > root.last.total)
                root.cpu = 1 - (idle - root.last.idle) / (total - root.last.total);
            const dt = (now - root.last.time) / 1000;
            root.rxRate = Math.max(0, (net[0] - root.last.rx) / dt);
            root.txRate = Math.max(0, (net[1] - root.last.tx) / dt);
        }
        root.last = { idle, total, rx: net[0], tx: net[1], time: now };

        root.memTotal = (kv.MemTotal?.[0] ?? 0) * 1024;
        root.memUsed = root.memTotal - (kv.MemAvailable?.[0] ?? 0) * 1024;
        root.swapTotal = (kv.SwapTotal?.[0] ?? 0) * 1024;
        root.swapUsed = root.swapTotal - (kv.SwapFree?.[0] ?? 0) * 1024;
        root.temp = (kv.temp?.[0] ?? 0) / 1000;
        root.diskUsed = kv.disk?.[0] ?? 0;
        root.diskTotal = kv.disk?.[1] ?? 0;
        root.uptime = kv.up?.[0] ?? 0;

        // Live per-process CPU: tick growth since the previous sample, as % of one core.
        const [hz, page] = kv.hz ?? [100, 4096];
        const elapsed = prevTime ? (now - prevTime) / 1000 : 0;
        const ticks = {};
        const rows = [];
        for (const [pid, t, rss, name] of pids) {
            ticks[pid] = t;
            const prev = root.lastTicks[pid];
            if (elapsed > 0 && prev !== undefined)
                rows.push({ cpu: (t - prev) / hz / elapsed * 100, mem: root.memTotal > 0 ? rss * page / root.memTotal * 100 : 0, name });
        }
        root.lastTicks = ticks;
        root.procs = rows.sort((a, b) => b.cpu - a.cpu).slice(0, 5);
    }
}
