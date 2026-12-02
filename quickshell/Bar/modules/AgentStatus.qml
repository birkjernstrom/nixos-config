import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Common
import qs.Widgets

BarItem {
    id: root

    visible: Agents.total > 0
    interactive: true

    onClicked: Quickshell.execDetached(["qs", "ipc", "call", "pathway", "agents"])

    tooltip: [Agents.waiting > 0 ? `${Agents.waiting} waiting` : "", Agents.working > 0 ? `${Agents.working} working` : "", `${Agents.total} total`].filter(p => p !== "").join(" · ")

    RowLayout {
        spacing: 2

        Icon {
            Layout.alignment: Qt.AlignVCenter
            glyph: Icons.agent(Agents.working > 0 ? "working" : "done")
            color: Agents.working > 0 ? Theme.agentWorking : Theme.agentIdle
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 2
            text: Agents.total
            color: Agents.working > 0 ? Theme.agentWorking : Theme.agentIdle
        }

        Icon {
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 6
            visible: Agents.waiting > 0
            glyph: Icons.agentWaiting
            color: Theme.agentWaiting
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 2
            visible: Agents.waiting > 0
            text: Agents.waiting
            color: Theme.agentWaiting
        }
    }
}
