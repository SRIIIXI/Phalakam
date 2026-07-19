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
        "/usr/local/share/phalakam/icons",
        "/usr/local/share/icons",
        "/usr/share/icons"
    });

    QIcon::setThemeName("Papirus");
}

void Controller::Initialize()
{

    listofDisks_.clear();

    // Fixed entries
    listofDisks_.append(DiskInfo("Home", "/home/xyz", "Fixed", "home_icon.png"));
    listofDisks_.append(DiskInfo("File System", "/", "Fixed", "root_icon.png"));

    // TODO: Detect mounted/unmounted disks
    // Example placeholder
    listofDisks_.append(DiskInfo("DataDisk", "/mnt/data", "Mounted", "disk_icon.png"));
    listofDisks_.append(DiskInfo("Backup", "/mnt/backup", "Unmounted", "disk_icon.png"));

    // TODO: Detect network drives
    listofDisks_.append(DiskInfo("NAS", "//192.168.1.100/share", "Network", "network_icon.png"));

    emit IsDarkThemeChanged();
    emit ThemeChanged();

    emit DiskListChanged();
    emit reloadDiskList();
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
