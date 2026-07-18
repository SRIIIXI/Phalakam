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

void Controller::invokeExit()
{
    exit(0);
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

QList<DiskInfo> Controller::getDiskList()
{
    return listofDisks_;
}

QList<FileEntryInfo> Controller::getFileEntryList()
{
    return listofFileEntries_;
}
