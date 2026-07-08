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

    property bool isDirty : false
    property bool isNewFile: true

    property int iconHeight : 40
    property int iconWidth : 40

    property string currentFile : "untitled.txt"

    title: "Lekhak Editor"

    Component.onCompleted:
    {
        isDirty = false
        isNewFile = true
        title = "Lekhak Editor | untitled.txt"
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
                    text: "&New"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/document-new")
                    }

                    onClicked:
                    {
                        // Always check existing content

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

                        isNewFile = true
                        isDirty = false
                        edittext.text = ""
                        currentFile = "untitled.txt"
                        window.title = "Lekhak Editor | " + currentFile
                    }
                }

                ItemDelegate
                {
                    text: "&Open ..."
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/document-open")
                    }

                    onClicked:
                    {
                        fileOpenDialog.open()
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
                    text: "Save &As ..."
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
                    text: "&Undo"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-undo")
                    }
                }

                ItemDelegate
                {
                    text: "&Redo"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-redo")
                    }
                }

                ItemDelegate
                {
                    text: "Find and Rep&lace"
                    width: parent.width

                    icon
                    {
                        source: applicationData.invokeGetIcon("actions/edit-find-replace")
                    }

                    onClicked:
                    {
                        findreplace.open()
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

    FileDialog
    {
        id: fileOpenDialog
        title: "Select a file"
        nameFilters: [ "Text files (*.txt)", "All files (*)" ]
        fileMode: FileDialog.OpenFile
        onAccepted:
        {
            var fl = fileOpenDialog.currentFile

            if(applicationData.invokeOpenFile(fl))
            {
                window.title =  "Lekhak Editor | " + applicationData.invokeGetFileLocalName()
                edittext.text =  applicationData.invokeGetFileContent();
                applyFileHighlight(edittext, applicationData.invokeGetFileLocalName())
            }
            drawer.close()
        }
    }

    FileDialog
    {
        id: fileSaveDialog
        title: "Save file as"
        nameFilters: [ "Text files (*.txt)", "All files (*)" ]
        fileMode: FileDialog.SaveFile
        onAccepted:
        {
            var fl = currentFile
            if (fl)
            {
                if (applicationData.invokeSaveFile(fl, edittext.text))
                {
                    currentFile = fl
                    isDirty = false
                    isNewFile = false
                    window.title = "Lekhak Editor | " + currentFile
                }
                else
                {
                    console.log("Save As failed for " + fl)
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
        ConfigurationPage
        {
            id: cfgpg
        }
    }

    Popup
    {
        id: findreplace
        height: parent.height
        width: parent.width*0.25
        x: (parent.width - parent.width*0.25)
        modal: true
        FindReplacePage
        {
            id: fdrppg
        }
    }

    function saveAs()
    {
        fileSaveDialog.open()
    }

    function save()
    {
        // Save to the current file
        if (applicationData.invokeSaveFile(currentFile, edittext.text))
        {
            isDirty = false
            isNewFile = false
            window.title = "Lekhak Editor | " + currentFile
        }
        else
        {
            console.log("Save failed for " + currentFile)
        }
    }

    function highlightWord(textArea, searchTerm)
    {
        if (!searchTerm || searchTerm.length === 0)
        {
            textArea.text = textArea.plainText; // reset
            return;
        }

        let escaped = searchTerm.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"); // regex escape
        let regex = new RegExp(escaped, "gi");

        let highlighted = textArea.plainText.replace(regex, match =>
            "<span style='background-color: yellow;'>" + match + "</span>"
        );

        textArea.textFormat = TextEdit.RichText;
        textArea.text = highlighted;
    }

    function applyFileHighlight(textArea, fileName)
    {
        let ext = fileName.split('.').pop().toLowerCase();

        switch (ext)
        {
        case "ini":
        case "cfg":
        case "config":
        case "yaml":
        case "toml":
            {
                // Highlight key=value or key: value pairs
                let lines = textArea.text.split("\n");
                let highlighted = lines.map(line => {
                    let parts = line.split(/[:=]/);
                    if (parts.length > 1)
                                                {
                        return "<span style='color:blue'>" + parts[0].trim() +
                               "</span><span style='color:gray'>=</span>" +
                               "<span style='color:green'>" + parts.slice(1).join("=") + "</span>";
                    }
                    return line;
                }).join("<br>");
                textArea.textFormat = TextEdit.RichText;
                textArea.text = highlighted;
            }
            break;

        case "csv":
            {
                let lines = textArea.text.split("\n");
                let highlighted = lines.map((line, idx) => {
                    let parts = line.split(",");
                    return parts.map(p =>
                        idx === 0 ? "<b style='color:purple'>" + p + "</b>" : p
                    ).join("<span style='color:gray'>,</span>");
                }).join("<br>");
                textArea.textFormat = TextEdit.RichText;
                textArea.text = highlighted;
            }
            break;

        case "txt":
            {
                // Plain text, no special highlighting
                textArea.textFormat = TextEdit.PlainText;
                textArea.text = textArea.text;
            }
            break;

        default:
            {
                // Unknown extension: just show plain text
                textArea.textFormat = TextEdit.PlainText;
                textArea.text = textArea.text;
            }
            break;
        }
    }
}
