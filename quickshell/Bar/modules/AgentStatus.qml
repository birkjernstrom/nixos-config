import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Common
import qs.Widgets

BarItem {
    id: root

    visible: Agents.total > 0
    interactive: true

    readonly property color tint: Agents.overall === "waiting" ? Theme.agentWaiting : Agents.overall === "working" ? Theme.agentWorking : Theme.agentIdle

    onClicked: Quickshell.execDetached(["qs", "ipc", "call", "pathway", "agents"])

    tooltip: [Agents.waiting > 0 ? `${Agents.waiting} waiting` : "", Agents.working > 0 ? `${Agents.working} working` : "", `${Agents.total} total`].filter(p => p !== "").join(" · ")

    RowLayout {
        spacing: 2

        Icon {
            Layout.alignment: Qt.AlignVCenter
            glyph: Icons.agentBar
            offsetY: 1
            color: root.tint
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 5
            Layout.topMargin: 2
            text: Agents.total
            color: root.tint
        }
    }
}
