#include "Controller.hpp"

Controller* controllerInstance = nullptr;

Controller::Controller(QGuiApplication *appPtr, QObject *parent)
    : QObject(parent)
{
    controllerInstance = this;
    app = appPtr;
    appVersion_ = "1.0.0";
    isDarkTheme_ = true;
    baseIconPath_ = "/usr/share/icons/oxygen/base/32x32/";

    if(app->palette().window().color().value() > app->palette().windowText().color().value())
    {
        isDarkTheme_ = false;
    }
    else
    {
        isDarkTheme_ = true;
    }

    QIcon::setThemeSearchPaths({
        "/usr/local/share/mydesktop/icons",
        "/usr/local/share/icons",
        "/usr/share/icons"
    });

    QIcon::setThemeName("Papirus");

    QFontDatabase fontDatabase;
    QStringList families = fontDatabase.families();

    for (const QString &family : families)
    {
        if (fontDatabase.isFixedPitch(family))
        {
            fontList_.append(family);
        }
    }

    if(fontList_.count() < 1)
    {
        fontList_.append("Monospace");
    }

    emit MonospaceFontListChanged();

}

void Controller::Initialize()
{
    emit IsDarkThemeChanged();
    emit ThemeChanged();
}

bool Controller::getIsDarkTheme()
{
    return isDarkTheme_;
}

QString Controller::invokeGetAppVersion()
{
    return appVersion_;
}

void Controller::invokeCancel()
{
}

QString Controller::invokeGetIcon(QString strIconName)
{
    QString nmsvg = "file://" + baseIconPath_ + strIconName + ".svg";
    QFile flsvg(nmsvg);

    if(flsvg.exists())
    {
        return nmsvg;
    }

    return "file://" + baseIconPath_ + strIconName + ".png";
}

void Controller::invokeExit()
{
    exit(0);
}

bool Controller::invokeOpenFile(QUrl strFileName)
{
    if(strFileName.isValid())
    {
        localFile_ = strFileName.toLocalFile();
        return true;
    }
    else
    {
        return false;
    }
}

QString Controller::invokeGetFileLocalName()
{
    return localFile_;
}

QString Controller::invokeGetFileContent()
{
    QFile file(localFile_);

    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
    {
        return "";
    }

    QString content;

    QByteArray line = file.readAll();

    content = line.toStdString().c_str();

    return content;
}

bool Controller::invokeSaveFile(QString strFileName, QString strContent)
{
    QFile file(strFileName);

    if (!file.open(QIODevice::WriteOnly | QIODevice::Text))
    {
        qWarning() << "Failed to open file for writing:" << strFileName;
        return false;
    }

    QTextStream out(&file);
    out.setEncoding(QStringConverter::Utf8); // Ensures proper encoding for ASCII/UTF-8 text
    out << strContent;
    file.close();

    return true;
}

QStringList Controller::getMonospaceFontList()
{
    return fontList_;
}
