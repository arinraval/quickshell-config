//@ pragma IconTheme Papirus-Dark
//@ pragma UseQApplication

import Quickshell
import QtQuick
import Quickshell
import QtQuick

import qs.src
import qs.src.applets
import qs.src.components

ShellRoot {
    OSD {
        screen: bar.screen
    }
    NotificationDaemon {
        id: notificationDaemon

        screen: bar.screen

        centreOpen: notificationsApplet.active
    }

    PanelWindow {
        id: bar
        focusable: spotlight.visible

        anchors {
            left: true
            top: true
            bottom: true
        }

        implicitWidth: 48
        color: "transparent"

        // Set distance from edge to bar
        margins {
            left: 6
            top: 6
            bottom: 6
            right: 0
        }

        Rectangle {
            anchors.fill: parent

            color: "#BF313244"
            radius: width / 2

            border.color: "#26FFFFFF"
            border.width: 1

            antialiasing: true
        }


        // Arch Linux logo for spotlight search
        Rectangle {
            id: archLogo

            anchors {
                top: parent.top
                horizontalCenter: parent.horizontalCenter
                topMargin: 6
            }

            width: parent.width - 8
            height: width
            radius: width / 2

            color: mouse.containsMouse || spotlight.visible
            ? "#33ffffff"
            : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }

            Image {
                anchors.centerIn: parent
                source: "icons/arch.svg"
                width: parent.width * 0.65
                height: width
                fillMode: Image.PreserveAspectFit
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: spotlight.toggle()
            }
        }
        
        //---------------------------------------------------
        Separator {
            id: separator1

            anchors {
                top: archLogo.bottom
                topMargin: 12
                horizontalCenter: parent.horizontalCenter
            }
        }
        //---------------------------------------------------  

        Spotlight {
            id: spotlight
            anchorItem: archLogo
            barWindow: bar
        }

        Taskbar {
            id: tasks

            anchors {
                top: archLogo.bottom
                topMargin: 12
                bottom: taskbarSeparator.top
                bottomMargin: 12

                left: parent.left
                right: parent.right
            }
        }

        Separator {
            id: taskbarSeparator

            anchors {
                bottom: bluetoothApplet.top
                bottomMargin: Theme.separatorSpacing
                horizontalCenter: parent.horizontalCenter
            }
        }
        Bluetooth {
            id: bluetoothApplet

            anchors {
                bottom: networkApplet.top
                bottomMargin: Theme.spacing
                horizontalCenter: parent.horizontalCenter
            }
        }
        
        Network {
            id: networkApplet

            anchors {
                bottom: audioApplet.top
                bottomMargin: Theme.spacing
                horizontalCenter: parent.horizontalCenter
            }
        }
        

        SystemTray {
            id: systemTrayApplet

            anchors {
                bottom: bluetoothApplet.top
                bottomMargin: 8

                left: parent.left
                right: parent.right
            }
        }

        Audio {
            id: audioApplet

            anchors {
                bottom: batteryApplet.top
                bottomMargin: Theme.spacing
                horizontalCenter: parent.horizontalCenter
            }
        }

        Battery {
            id: batteryApplet

            anchors {
                bottom: notificationsApplet.top
                bottomMargin: Theme.separatorSpacing
                horizontalCenter: parent.horizontalCenter
            }
        }
        Notifications {
            id: notificationsApplet

            daemon: notificationDaemon

            anchors {
                bottom: informationSeparator.top
                bottomMargin: Theme.separatorSpacing
                horizontalCenter: parent.horizontalCenter
            }
        }

        Separator {
            id: informationSeparator

            anchors {
                bottom: weatherApplet.top
                bottomMargin: Theme.separatorSpacing
                horizontalCenter: parent.horizontalCenter
            }
        }

        Weather {
            id: weatherApplet

            anchors {
                bottom: clockApplet.top
                bottomMargin: 4
                horizontalCenter: parent.horizontalCenter
            }
        }

        Clock {
            id: clockApplet

            anchors {
                bottom: powerSeparator.top
                bottomMargin: Theme.separatorSpacing
                horizontalCenter: parent.horizontalCenter
            }
        }

        Separator {
            id: powerSeparator

            anchors {
                bottom: powerApplet.top
                bottomMargin: Theme.separatorSpacing
                horizontalCenter: parent.horizontalCenter
            }
        }

        Power {
            id: powerApplet

            anchors {
                bottom: parent.bottom
                bottomMargin: 6
                horizontalCenter: parent.horizontalCenter
            }
        }
    }
}