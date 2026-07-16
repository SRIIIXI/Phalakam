import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import QtQuick.Controls.Fusion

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

    font: "Liberation Sans"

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
            font: "Liberation Sans"
            height: window.height

            Column
            {
                anchors.fill: parent

                ItemDelegate
                {
                    text: "&New"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/document-new")
                    // }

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

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/document-open")
                    // }

                    onClicked:
                    {
                        fileOpenDialog.open()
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
                    text: "Save &As ..."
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
                    text: "&Undo"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-undo")
                    // }
                }

                ItemDelegate
                {
                    text: "&Redo"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-redo")
                    // }
                }

                ItemDelegate
                {
                    text: "Find and Rep&lace"
                    width: parent.width

                    // icon
                    // {
                    //     source: applicationData.invokeGetIcon("actions/edit-find-replace")
                    // }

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

            ScrollView
            {
                width: parent.width
                height: parent.height - statusbar.height
                anchors.margins: 0

                Label
                {
                    id: linearea
                    width: 48
                    height: parent.height
                    anchors.left: parent.left
                    anchors.margins: 0
                }

                TextEdit
                {
                    id: edittext
                    width: parent.width - linearea.width
                    height: parent.height;
                    anchors.right: parent.right
                    anchors.margins: 0
                    color: "black"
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
                padding: 0
                topPadding: 0
                bottomPadding: 0
                leftPadding: 0
                rightPadding: 0
                Rectangle
                {
                    color: "lightgrey"
                    anchors.fill: parent
                }
            }
        }
    }

    FileDialog
    {
        id: fileOpenDialog
        title: "Select a file"
        nameFilters: [ "Text files (*.txt)", "CSV files (*.csv)", "Configuration files (*.conf)", "INI files (*.ini)", "XML files (*.xml)", "Shell scripts (*.sh)", "All files (*)" ]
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
        nameFilters: [ "Text files (*.txt)", "CSV files (*.csv)", "Configuration files (*.conf)", "INI files (*.ini)", "XML files (*.xml)", "Shell scripts (*.sh)", "All files (*)" ]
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

        Column
        {
            spacing: 15
            anchors.centerIn: parent

            Row
            {
                spacing: 10
                Label { text: "Font:"; font: "Liberation Sans" }
                ComboBox
                {
                    font: "Liberation Sans"
                    id: fontSelector
                    //model: ["Monospace", "Courier", "Arial", "Times New Roman"]
                    model: applicationData.MonospaceFontList
                    onCurrentTextChanged:
                    {
                        edittext.font = currentText
                    }
                }
            }

            Row
            {
                spacing: 10
                Label { text: "Show Line Numbers:"; font: "Liberation Sans" }
                Switch
                {
                    id: lineNumberToggle
                    checked: true
                    onCheckedChanged: window.toggleLineNumbers(checked)
                }
            }

            Button
            {
                text: "Close"
                font: "Liberation Sans"
                onClicked: configuration.close()
            }
        }
    }

    Popup
    {
        id: findreplace
        height: parent.height
        width: parent.width*0.25
        x: (parent.width - parent.width*0.25)
        modal: true

        Column
        {
            spacing: 10
            anchors.centerIn: parent

            TextField
            {
                id: findField
                placeholderText: "Find..."
            }

            Row
            {
                spacing: 10
                Button
                {
                    text: "Find Next";
                    font: "Liberation Sans"
                    onClicked: window.highlightWord(edittext, findField.text)
                }
            }

            TextField
            {
                id: replaceField
                placeholderText: "Replace with..."
            }

            Row
            {
                spacing: 10
                Button { text: "Replace"; font: "Liberation Sans"; onClicked: window.replace(edittext, findField.text, replaceField.text) }
                Button { text: "Replace All"; font: "Liberation Sans"; onClicked: window.replaceAll(edittext, findField.text, replaceField.text) }
            }

            Row
            {
                spacing: 10
                Button { text: "Close"; font: "Liberation Sans"; onClicked: findreplace.close() }
            }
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

    function toggleLineNumbers(toggle)
    {
        if(toggle === true)
        {

        }
        else
        {
            linearea.text = ""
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

    // Replace first occurrence
    function replaceWord(textArea, searchTerm, replaceTerm)
    {
        let regex = new RegExp(searchTerm, "i");
        textArea.text = textArea.plainText.replace(regex, replaceTerm);
    }

    // Replace all occurrences
    function replaceAllWords(textArea, searchTerm, replaceTerm)
    {
        let regex = new RegExp(searchTerm, "gi");
        textArea.text = textArea.plainText.replace(regex, replaceTerm);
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
