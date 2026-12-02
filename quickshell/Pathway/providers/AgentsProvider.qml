pragma Singleton

import Quickshell
import qs.Common

Singleton {
    id: root

    readonly property bool wide: true

    function git(a): string {
        const d = Agents.diffs[a.workdir];
        if (!d)
            return "-";
        return `<font color="${Theme.agentDone}">+${d.add}</font> <font color="${Themes.base08}">-${d.del}</font>`;
    }

    readonly property var label: ({ waiting: "needs input", working: "working", done: "done" })

    function tint(a): color {
        return a.status === "waiting" ? Theme.agentWaiting : a.status === "working" ? Theme.agentWorking : Theme.agentDone;
    }

    readonly property var items: Agents.agents.map(a => ({
                id: `agent:${a.pane_id}`,
                name: a.worktree,
                columns: [
                    { text: a.project, width: 110 },
                    { text: a.branch && a.branch !== a.worktree ? `${a.worktree} <font color="${Theme.fgSubtle}">${a.branch}</font>` : a.worktree, width: 190, color: Theme.fg },
                    { text: root.git(a), width: 110, mono: true },
                    { text: Agents.title(a) },
                    { text: `<b>${root.label[a.status] ?? a.status}</b>`, width: 90, color: root.tint(a) },
                    { text: Agents.age(a), width: 70, right: true, mono: true, color: a.status === "done" ? undefined : root.tint(a) }
                ],
                icon: "",
                keywords: [a.project, a.worktree, a.branch, a.session, a.status, Agents.title(a)],
                kind: `agent-${a.status}`,
                frecency: false,
                activate: () => Agents.jump(a.pane_id)
            }))
}
