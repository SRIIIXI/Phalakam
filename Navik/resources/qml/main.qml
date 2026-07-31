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
    property variant fileEntriesModel :  []
    property string  breadcrumbstring: applicationData.CurrentPath;

    property int lastModifiedWidth: 200
    property int sizeWidth: 100
    property int permissionWidth: 150
    property int ownerWidth: 150

    title: "Navik File Manager"

    Component.onCompleted:
    {
        title = "Navik File Manager"
        diskDevicesModel = applicationData.DiskList;
        fileEntriesModel = applicationData.FileEntryList;
        breadcrumbstring = applicationData.CurrentPath;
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

                    icon
                    {
                        source: "../images/dummy.svg"
                    }

                    onClicked:
                    {
                    }
                }

                MenuSeparator
                {
                    width: parent.width
                }

                ItemDelegate
                {
                    text: "&New Directory ..."
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }

                    onClicked:
                    {
                    }
                }

                ItemDelegate
                {
                    text: "&New File ..."
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }

                    onClicked:
                    {
                    }
                }

                ItemDelegate
                {
                    text: "Find"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }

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

                    icon
                    {
                        source: "../images/dummy.svg"
                    }
                }

                ItemDelegate
                {
                    text: "&Copy"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }
                }

                ItemDelegate
                {
                    text: "Cu&t"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }
                }

                ItemDelegate
                {
                    text: "&Paste"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }
                }

                ItemDelegate
                {
                    text: "Extract"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }
                }

                ItemDelegate
                {
                    text: "Compress"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }
                }

                ItemDelegate
                {
                    text: "Rename"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }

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

                    icon
                    {
                        source: "../images/dummy.svg"
                    }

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

                    icon
                    {
                        source: "../images/dummy.svg"
                    }
                }

                ItemDelegate
                {
                    text: "E&xit"
                    width: parent.width

                    icon
                    {
                        source: "../images/dummy.svg"
                    }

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
                height: 36
                padding: 0
                topPadding: 0
                bottomPadding: 0
                leftPadding: 0
                rightPadding: 0

                Rectangle
                {
                    anchors.fill: parent
                    color: "darkgrey"
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle
                    {
                        id: spacer
                        width: 10
                        height: parent.height
                        color: "transparent"
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle
                    {
                        width: parent.width - spacer.width
                        height: parent.height
                        color: "transparent"
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right

                        Row
                        {
                            id: breadcrumbRow
                            anchors.verticalCenter: parent.verticalCenter
                            Repeater
                            {
                                model: breadcrumbstring.split('/')
                                delegate: Row
                                {
                                    Text
                                    {
                                        text: modelData
                                        MouseArea
                                        {
                                            anchors.fill: parent
                                            onClicked: applicationData.invokeProcessBreadCrumb(index)
                                        }
                                    }
                                    Text { text: "/" ; visible: index < breadcrumbRow.children.length - 1 }
                                }
                            }
                        }
                    }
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
                anchors.left: parent.left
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

                            Rectangle
                            {
                                height: 10
                                width: 10
                                color: "transparent"
                            }

                            Image
                            {
                                source: "../images/dummy.svg"
                                width: 24
                                height: 24
                            }

                            Text
                            {
                                text:  diskDevicesModel[index].DiskName //model.DiskName
                                font.pixelSize: 14
                                font.bold: diskDevicesModel[index].IsSelected === true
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

                RowLayout
                {
                    id: fileListViewHeader
                    width: parent.width
                    height: 32

                    CheckBox{}
                    Button { font: "Liberation Sans"; padding: 0; topPadding: 0; bottomPadding: 0; leftPadding: 0; rightPadding: 0; flat: true; text: "Name"; Layout.fillWidth: true }
                    Button { font: "Liberation Sans"; padding: 0; topPadding: 0; bottomPadding: 0; leftPadding: 0; rightPadding: 0; flat: true; text: "Last Modified"; Layout.preferredWidth: lastModifiedWidth }
                    Button { font: "Liberation Sans"; padding: 0; topPadding: 0; bottomPadding: 0; leftPadding: 0; rightPadding: 0; flat: true; text: "Size"; Layout.preferredWidth: sizeWidth }
                    Button { font: "Liberation Sans"; padding: 0; topPadding: 0; bottomPadding: 0; leftPadding: 0; rightPadding: 0; flat: true; text: "Owner"; Layout.preferredWidth: ownerWidth }
                    Button { font: "Liberation Sans"; padding: 0; topPadding: 0; bottomPadding: 0; leftPadding: 0; rightPadding: 0; flat: true; text: "Permission"; Layout.preferredWidth: permissionWidth }
                }

                Rectangle
                {
                    // filler to set the backgroud
                    width: parent.width
                    height: dirlistarea.height - fileListViewHeader.height
                    anchors.top : fileListViewHeader.bottom
                    anchors.right: parent.right
                }

                // File list
                ListView
                {
                    id: fileListView
                    width: parent.width
                    height: dirlistarea.height - fileListViewHeader.height
                    anchors.top : fileListViewHeader.bottom
                    anchors.right: parent.right
                    clip: true

                    model:fileEntriesModel

                    delegate: Rectangle
                    {
                        id: fileListDelegate
                        height: 32
                        width: parent.width
                        anchors.right: parent.right

                        CheckBox{ id: chk;}
                        Text {  id: col1; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: fileEntriesModel[index].FileName; anchors.left: chk.right; anchors.right: col2.left}
                        Text {  id: col2; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: fileEntriesModel[index].DateModified; width: lastModifiedWidth; anchors.right: col3.left }
                        Text {  id: col3; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: fileEntriesModel[index].FileSize; width: sizeWidth; anchors.right: col4.left }
                        Text {  id: col4; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: fileEntriesModel[index].Owner; width: ownerWidth; anchors.right: col5.left }
                        Text {  id: col5; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: fileEntriesModel[index].FilePermissions; width: permissionWidth; anchors.right: parent.right}

                        MouseArea
                        {
                            anchors.fill: parent
                            onClicked:
                            {
                                console.log("Clicked")
                            }

                            onDoubleClicked:
                            {
                                console.log("Double Clicked")
                                applicationData.invokeLoadDirectory(fileEntriesModel[index].FullPath);
                            }
                        }
                    }
                }
            }

            Pane
            {
                id: statusbar
                width: parent.width
                anchors.top: dirlistarea.bottom
                height: 36
                padding: 0
                topPadding: 0
                bottomPadding: 0
                leftPadding: 0
                rightPadding: 0
                Rectangle
                {
                    anchors.fill: parent
                    color: "darkgrey"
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
                Label { text: "Font:"; font: "Liberation Sans"}
                ComboBox
                {
                    id: fontSelector
                    model: ["Monospace", "Courier", "Arial", "Times New Roman"]
                    font: "Liberation Sans"
                    onCurrentTextChanged: window.font = currentText
                }
            }

            Button { text: "Close"; font: "Liberation Sans"; onClicked: configuration.close() }
        }
    }

    Connections
    {
        target: applicationData

        function onReloadDiskList()
        {
            diskDevicesModel = applicationData.DiskList;
            fileEntriesModel = applicationData.FileEntryList;
            breadcrumbstring = applicationData.CurrentPath;
        }

        function onReloadFileEntryList()
        {
            fileEntriesModel = applicationData.FileEntryList;
            breadcrumbstring = applicationData.CurrentPath;
        }
    }
}
