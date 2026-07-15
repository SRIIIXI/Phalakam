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


    title: "Navik File Manager"

    Component.onCompleted:
    {
        title = "Navik File Manager"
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
            width: window.width * 0.25
            height: window.height

            Column
            {
                anchors.fill: parent

                ItemDelegate
                {
                    text: "File Properties"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/document-open")
                    }

                    onClicked:
                    {
                    }
                }

                ItemDelegate
                {
                    text: "&Save"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/document-save")
                    }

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

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/document-save-as")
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
                        source: applicationData.invokeGetIcon("actions/edit-select-all")
                    }
                }

                ItemDelegate
                {
                    text: "&Copy"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-copy")
                    }
                }

                ItemDelegate
                {
                    text: "Cu&t"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-cut")
                    }
                }

                ItemDelegate
                {
                    text: "&Paste"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-paste")
                    }
                }

                ItemDelegate
                {
                    text: "Extract"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-undo")
                    }
                }

                ItemDelegate
                {
                    text: "Compress"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-redo")
                    }
                }

                ItemDelegate
                {
                    text: "Rename"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-find-replace")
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
                        source: applicationData.invokeGetIcon("actions/configure")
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
                        source: applicationData.invokeGetIcon("actions/help-about")
                    }
                }

                ItemDelegate
                {
                    text: "E&xit"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/system-log-out")
                    }

                    onClicked:
                    {
                        if(isDirty)
                        {
                            if(isNewFile)
                            {
                                saveAs()
                            }
                            else
                            {
                                save()
                            }
                        }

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

            ScrollView
            {
                width: parent.width
                height: parent.height - statusbar.height
                anchors.margins: 0

                Text
                {
                    id: linearea
                    width: 48
                    height: parent.height
                    anchors.left: parent.left
                    anchors.margins: 0
                }

                TextArea
                {
                    id: edittext
                    width: parent.width - linearea.width
                    height: parent.height;
                    anchors.right: parent.right
                    anchors.margins: 0
                    onContentSizeChanged:
                    {
                        window.title = "Lekhak Editor | *" + currentFile
                        isDirty = true
                    }
                }
            }

            Pane
            {
                id: statusbar
                width: parent.width
                anchors.bottom: parent.bottom
                height: 40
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

            Row
            {
                spacing: 10
                Label { text: "Show Line Numbers:" }
                Switch
                {
                    id: lineNumberToggle
                    checked: true
                    onCheckedChanged: window.toggleLineNumbers(checked)
                }
            }

            Button { text: "Close"; onClicked: configuration.close() }
        }
    }

}
