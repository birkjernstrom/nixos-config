import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.Common
import qs.Widgets

// One ResultItem. Purely presentational - selection and activation are the
// list's job.
Rectangle {
    id: root

    required property var item
    required property bool selected
    readonly property bool section: root.item.kind === "section"

    implicitHeight: root.section ? 32 : Theme.pathwayRowHeight
    radius: Theme.radius
    color: root.selected && !root.section ? Theme.bgHover : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    IconImage {
        id: icon

        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 24
        // `true` asks for a fallback rather than an error when the theme has no
        // matching icon - but that fallback can still resolve to nothing, so
        // render only on a confirmed load and let the glyph below cover the rest.
        source: root.item.icon ? Quickshell.iconPath(root.item.icon, true) : ""
        visible: source !== "" && icon.status === Image.Ready
    }

    StyledText {
        id: fallbackIcon

        anchors.centerIn: icon
        icon: true
        text: {
            if (root.item.kind === "clip")
                return Icons.clipboard;
            if (root.item.kind === "clip-binary")
                return Icons.image;
            if (root.item.kind === "theme" || root.item.id === "command:theme")
                return Icons.theme;
            if (root.item.kind === "wallpaper" || root.item.id === "command:wallpaper")
                return Icons.image;
            if (root.item.id === "command:dnd")
                return Icons.bellOff;
            if (root.item.kind === "webcam")
                return Icons.webcam;
            if (root.item.kind === "calc")
                return Icons.calculator;
            if (root.item.kind === "keybind" || root.item.id === "command:keybinds")
                return Icons.keyboard;
            if (root.item.kind === "linear-task")
                return Icons.taskAdd;
            if (root.item.id?.startsWith("linear-team:"))
                return Icons.team;
            if (root.item.id?.startsWith("mcp:"))
                return Icons.chat;
            if (root.item.kind?.startsWith("agent-"))
                return Icons.agent(root.item.kind.slice(6));
            return Icons.app;
        }
        color: {
            if (root.item.kind === "agent-waiting")
                return Theme.agentWaiting;
            if (root.item.kind === "agent-working")
                return Theme.agentWorking;
            if (root.item.kind === "agent-done")
                return Theme.agentDone;
            return Theme.fgDim;
        }
        visible: !icon.visible && !root.section
    }

    StyledText {
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 4
        text: root.item.name ?? ""
        color: Theme.accent
        font.bold: true
        visible: root.section
    }

    // Bounded on both sides so a long name (a clipboard preview is the whole
    // entry) elides rather than running under the chevron.
    RowLayout {
        anchors.left: icon.right
        anchors.leftMargin: 12
        anchors.right: swatch.visible ? swatch.left : preview.visible ? preview.left : chevron.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        visible: !root.section && !root.item.columns

        StyledText {
            // Takes its natural width and no more, so the subtitle gets all the
            // slack. fillWidth here would make the two share the row and elide
            // the name even when there is room for it. minimumWidth 0 still lets
            // it shrink when the name alone overflows, as clipboard entries do.
            // Keybinds get a fixed column so the actions line up.
            Layout.fillWidth: false
            Layout.preferredWidth: root.item.kind === "keybind" ? 260 : implicitWidth
            Layout.maximumWidth: root.item.kind === "keybind" ? 260 : implicitWidth
            Layout.minimumWidth: 0

            text: root.item.name ?? ""
            color: Theme.fg
            font.pointSize: Theme.fontSize + 1
            elide: Text.ElideRight
        }

        StyledText {
            Layout.fillWidth: true
            Layout.minimumWidth: 0

            text: root.item.subtitle ?? ""
            color: Theme.fgDim
            elide: Text.ElideRight
            visible: text !== ""
        }
    }

    RowLayout {
        anchors.left: icon.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        visible: !!root.item.columns

        Repeater {
            model: root.item.columns ?? []

            StyledText {
                required property var modelData

                Layout.preferredWidth: modelData.width ?? -1
                Layout.fillWidth: !modelData.width
                Layout.minimumWidth: 0
                text: modelData.text
                textFormat: Text.StyledText
                color: modelData.color ?? (root.selected ? Theme.fgSubtle : Theme.fgDim)
                horizontalAlignment: modelData.right ? Text.AlignRight : Text.AlignLeft
                font.family: modelData.mono ? Theme.fontMono : Theme.fontFamily
                elide: Text.ElideRight
            }
        }
    }

    // Colour preview for theme rows. Nothing else sets `swatch`, so this costs
    // other rows one invisible Row.
    Row {
        id: swatch

        anchors.right: chevron.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        visible: root.item.swatch !== undefined

        Repeater {
            model: root.item.swatch ?? []

            Rectangle {
                required property color modelData

                width: 14
                height: 14
                radius: 3
                color: modelData
                border.color: Theme.border
                border.width: 1
            }
        }
    }

    // Thumbnail for wallpaper rows.
    ClippingRectangle {
        id: preview

        anchors.right: chevron.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 56
        height: 32
        radius: 4
        color: Theme.border
        visible: root.item.preview !== undefined

        Image {
            anchors.fill: parent
            source: root.item.preview ?? ""
            sourceSize.width: 112
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    StyledText {
        id: chevron

        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        icon: true
        text: Icons.chevronRight
        color: Theme.fgDim
        visible: root.item.kind === "module"
    }
}
