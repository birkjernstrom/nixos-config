pragma Singleton

import Quickshell
import qs.Common

Singleton {
    id: root

    readonly property var items: Agents.agents.map(a => ({
                id: `agent:${a.pane_id}`,
                name: Agents.title(a) || a.worktree,
                subtitle: [`${a.status} ${Agents.age(a)}`, a.project, a.branch, `tmux:${a.session}`].join(" · "),
                icon: "",
                keywords: [a.project, a.worktree, a.branch, a.session, a.status],
                kind: `agent-${a.status}`,
                frecency: false,
                activate: () => Agents.jump(a.pane_id)
            }))
}
