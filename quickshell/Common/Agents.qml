pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int staleAfter: 3600

    property var agents: []
    property var diffs: ({})

    readonly property int total: root.agents.length
    readonly property int waiting: root._count("waiting")
    readonly property int working: root._count("working")
    readonly property string overall: root.waiting > 0 ? "waiting" : root.working > 0 ? "working" : root.total > 0 ? "done" : ""

    readonly property var _rank: ({ waiting: 0, working: 1, done: 2 })

    function _count(status: string): int {
        return root.agents.filter(a => a.status === status).length;
    }

    function refresh(): void {
        listProc.running = true;
    }

    function refreshGit(): void {
        gitProc.command = ["sh", "-c", 'for d; do printf "%s\\t%s\\n" "$d" "$(git -C "$d" diff --shortstat HEAD 2>/dev/null)"; done', "sh", ...new Set(root.agents.map(a => a.workdir))];
        gitProc.running = true;
    }

    function jump(pane: string): void {
        Quickshell.execDetached(["sh", "-c", 'export TMUX_TMPDIR="$XDG_RUNTIME_DIR"; tmux switch-client -t "$1" \\; select-window -t "$1" \\; select-pane -t "$1" && hyprctl dispatch \'hl.dsp.focus({ window = "class:com.mitchellh.ghostty" })\'', "sh", pane]);
    }

    function title(agent): string {
        return (agent.title ?? "").replace(/^[^\w]+/, "");
    }

    function age(agent): string {
        const s = agent.elapsed_secs ?? 0;
        const pad = n => String(n).padStart(2, "0");
        return `${pad(Math.floor(s / 3600))}:${pad(Math.floor(s / 60) % 60)}:${pad(s % 60)}`;
    }

    Process {
        id: listProc

        command: ["workmux", "status", "--all", "--json"]
        environment: ({ TMUX_TMPDIR: Quickshell.env("XDG_RUNTIME_DIR") })
        stdout: StdioCollector {
            id: collector
        }
        onExited: {
            try {
                const agents = (JSON.parse(collector.text).agents ?? []).filter(a => a.status !== "done" || a.elapsed_secs < root.staleAfter);
                root.agents = agents.sort((a, b) => (root._rank[a.status] ?? 3) - (root._rank[b.status] ?? 3) || a.elapsed_secs - b.elapsed_secs);
            } catch (e) {}
        }
    }

    Process {
        id: gitProc

        stdout: StdioCollector {
            id: gitOut
        }
        onExited: {
            const diffs = {};
            for (const line of gitOut.text.split("\n")) {
                const [dir, stat] = line.split("\t");
                if (stat)
                    diffs[dir] = { add: +(stat.match(/(\d+) insertion/)?.[1] ?? 0), del: +(stat.match(/(\d+) deletion/)?.[1] ?? 0) };
            }
            root.diffs = diffs;
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
