import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow
{
    id: window
    visible: true
    width: 1024
    height: 768

    property int iconHeight : 40
    property int iconWidth : 40
    property variant diskDevicesModel :  []

    title: "Navik File Manager"

    Component.onCompleted:
    {
        title = "Navik File Manager"
        diskDevicesModel = applicationData.DiskList;
    }

    Row
    {
        id: rootlayout
        anchors.fill: parent;
        anchors.margins: 0

        Component.onCompleted:
        {
            drawer.close();
        }

        Drawer
        {
            id: drawer
            width: 240
            height: window.height
            font: "Liberation Sans"

            Column
            {
                anchors.fill: parent

                ItemDelegate
                {
                    text: "File Properties"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/document-open")
                    // }

                    onClicked:
                    {
                    }
                }

                ItemDelegate
                {
                    text: "&Save"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/document-save")
                    // }

                    onClicked:
                    {
                        //If this a new file then we need to make the FileDialog accept a file name input
                        //Don't care about the isDirty flag
                        if(isNewFile === true)
                        {
                            saveAs()
                        }
                        else
                        {
                            save()
                        }
                    }
                }

                ItemDelegate
                {
                    text: "Find"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/document-save-as")
                    // }

                    onClicked:
                    {
                        saveAs()
                    }
                }

                MenuSeparator
                {
                    width: parent.width
                }

                ItemDelegate
                {
                    text: "S&elect All"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-select-all")
                    // }
                }

                ItemDelegate
                {
                    text: "&Copy"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-copy")
                    // }
                }

                ItemDelegate
                {
                    text: "Cu&t"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-cut")
                    // }
                }

                ItemDelegate
                {
                    text: "&Paste"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-paste")
                    // }
                }

                ItemDelegate
                {
                    text: "Extract"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-undo")
                    // }
                }

                ItemDelegate
                {
                    text: "Compress"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-redo")
                    // }
                }

                ItemDelegate
                {
                    text: "Rename"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-find-replace")
                    // }

                    onClicked:
                    {
                        drawer.close()
                    }
                }

                MenuSeparator
                {
                    width: parent.width
                }

                ItemDelegate
                {
                    text: "Confi&guration"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/configure")
                    // }

                    onClicked:
                    {
                        configuration.open()
                        drawer.close()
                    }
                }

                ItemDelegate
                {
                    text: "&About"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/help-about")
                    // }
                }

                ItemDelegate
                {
                    text: "E&xit"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/system-log-out")
                    // }

                    onClicked:
                    {
                        applicationData.invokeExit()
                    }
                }
            }
        }

        Pane
        {
            id: navbar
            height: parent.height
            width: 48
            padding: 0
            topPadding: 0
            bottomPadding: 0
            leftPadding: 0
            rightPadding: 0

            ToolButton
            {
                width:iconWidth
                height: iconHeight
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                icon.source : "../images/MenuWhite.png";
                onClicked:
                {
                    drawer.open();
                }
                anchors.margins: 0
            }
        }

        Rectangle
        {
            id: clientarea
            height: parent.height
            width: parent.width - navbar.width
            anchors.margins: 0

            Pane
            {
                id: filepathview
                width: parent.width
                anchors.top: parent.top
                height: 48
                padding: 0
                topPadding: 0
                bottomPadding: 0
                leftPadding: 0
                rightPadding: 0

                Rectangle
                {
                    anchors.fill: parent
                    color: "lightgrey"
                }
            }

            Pane
            {
                id: devicelist
                height: parent.height
                width: 192
                anchors.margins: 0
                padding: 0
                topPadding: 0
                bottomPadding: 0
                leftPadding: 0
                rightPadding: 0
                anchors.left: parent.let
                anchors.top: filepathview.bottom

                Rectangle
                {
                    anchors.fill: parent
                    color : "lightgrey"
                }

                ListView
                {
                    id: diskListView
                    anchors.fill: parent
                    model: diskDevicesModel

                    delegate: Item
                    {
                        width: parent.width
                        height: 40

                        Row
                        {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8

                            //Image
                            //{
                            //    source: model.DiskIcon
                            //    width: 24
                            //    height: 24
                            //}

                            Text
                            {
                                text:  diskDevicesModel[index].DiskName //model.DiskName
                                font.pixelSize: 14
                            }
                        }

                        MouseArea
                        {
                            anchors.fill: parent
                            onClicked:
                            {
                                //fileViewRoot.folder = applicationData.DiskList.ResourceString
                            }
                        }
                    }
                }
            }

            Pane
            {
                id: dirlistarea
                width: parent.width - 192
                height: parent.height - statusbar.height - filepathview.height
                anchors.margins: 0
                anchors.top: filepathview.bottom
                anchors.right: parent.right
                padding: 0
                topPadding: 0
                bottomPadding: 0
                leftPadding: 0
                rightPadding: 0
                Rectangle
                {
                    anchors.fill: parent
                }
            }

            Pane
            {
                id: statusbar
                width: parent.width
                anchors.top: dirlistarea.bottom
                height: 48
                padding: 0
                topPadding: 0
                bottomPadding: 0
                leftPadding: 0
                rightPadding: 0
                Rectangle
                {
                    anchors.fill: parent
                    color: "lightgrey"
                }
            }
        }
    }

    Popup
    {
        id: configuration
        height: parent.height
        width: parent.width*0.25
        x: (parent.width - parent.width*0.25)
        modal: true

        Column
        {
            spacing: 15
            anchors.centerIn: parent

            Row
            {
                spacing: 10
                Label { text: "Font:" }
                ComboBox
                {
                    id: fontSelector
                    model: ["Monospace", "Courier", "Arial", "Times New Roman"]
                    onCurrentTextChanged: window.font = currentText
                }
            }

            Button { text: "Close"; onClicked: configuration.close() }
        }
    }

    Connections
    {
        target: applicationData

        function onReloadDiskList()
        {
            console.log("Received new device list")
            diskDevicesModel = applicationData.DiskList;
        }
    }
}
