import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property string logoPath: "/usr/share/pixmaps/archlinux-logo.svg"
    readonly property var workspaces: (NiriService.allWorkspaces || []).filter(w => !root.parentScreen || w.output === root.parentScreen.name)
    // Indicator size as a share of the pill, close to Dux's compact workspace style
    readonly property int dotHeight: 2 * Math.round(widgetThickness * 0.36 / 2)
    readonly property int dotWidth: Math.round(widgetThickness * 0.5)
    readonly property int activeWidth: Math.round(widgetThickness * 0.76)

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS

            Item {
                width: root.iconSizeLarge
                height: root.widgetThickness

                LauncherLogo {
                    anchors.centerIn: parent
                    mode: "custom"
                    customPath: root.logoPath
                    colorOverride: "primary"
                    size: root.iconSizeLarge
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.leftMargin: -Theme.spacingS
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton)
                            NiriService.toggleOverview();
                        else
                            Quickshell.execDetached(["dms", "ipc", "call", "spotlight", "toggle"]);
                    }
                }
            }

            Repeater {
                model: root.workspaces

                Item {
                    id: ws
                    required property var modelData

                    width: modelData.is_active ? root.activeWidth : root.dotWidth
                    height: root.widgetThickness

                    Behavior on width {
                        enabled: !Theme.reduceMotion
                        NumberAnimation {
                            duration: Theme.mediumDuration
                            easing.type: Easing.OutCubic
                        }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: root.dotHeight
                        radius: height / 2
                        color: ws.modelData.is_urgent ? Theme.error : ws.modelData.is_active ? Theme.primary : Theme.withAlpha(Theme.surfaceText, hover.containsMouse ? 0.5 : 0.3)
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NiriService.switchToWorkspace(ws.modelData.id)
                    }
                }
            }
        }
    }
}
