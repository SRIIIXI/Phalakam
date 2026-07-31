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
    setCurrentPath(QDir::homePath());
}

void Controller::Initialize()
{
    listofDisks_.clear();

    // Fixed entries
    listofDisks_.append(DiskInfo("Home", QDir::homePath(), "Fixed", "home_icon.png", true));
    listofDisks_.append(DiskInfo("File System", "/", "Fixed", "root_icon.png", false));

    // TODO: Detect mounted/unmounted disks
    // Example placeholder
    listofDisks_.append(DiskInfo("DataDisk", "/mnt/data", "Mounted", "disk_icon.png", false));
    listofDisks_.append(DiskInfo("Backup", "/mnt/backup", "Unmounted", "disk_icon.png", false));

    // TODO: Detect network drives
    listofDisks_.append(DiskInfo("NAS", "//192.168.1.100/share", "Network", "network_icon.png", false));

    emit IsDarkThemeChanged();
    emit ThemeChanged();

    emit DiskListChanged();
    emit reloadDiskList();

    LoadDirectory(QDir::homePath());

    emit FileEntryListChanged();
    emit reloadFileEntryList();

    emit CurrentPathChanged();
}

void Controller::invokeLoadDirectory(const QString &dirste)
{
    LoadDirectory(dirste);
    currentPath_ = dirste;
    emit FileEntryListChanged();
    emit reloadFileEntryList();
    emit CurrentPathChanged();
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

QString Controller::getCurrentPath()
{
    return currentPath_;
}

void Controller::setCurrentPath(const QString &str)
{
    currentPath_ = str;
    emit CurrentPathChanged();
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

void Controller::invokeProcessBreadCrumb(const quint32 index)
{
    QStringList tokens =  currentPath_.split('/', Qt::SkipEmptyParts);

    QString temp = "/";

    for(int idx = 0; idx < index; idx++)
    {
        temp += tokens.at(idx) + "/";
    }

    temp = temp.replace("//", "/");

    invokeLoadDirectory(temp);
}

QList<DiskInfo> Controller::getDiskList()
{
    return listofDisks_;
}

QList<FileEntryInfo> Controller::getFileEntryList()
{
    return listofFileEntries_;
}

void Controller::LoadDirectory(const QString &dirstr)
{
    listofFileEntries_.clear();

    QDir dir(dirstr);

    QFileInfoList entries = dir.entryInfoList(
        QDir::AllEntries |
            QDir::NoDotAndDotDot |
            QDir::Hidden,
        QDir::DirsFirst |
            QDir::IgnoreCase |
            QDir::Name);

    for (const QFileInfo &fi : entries)
    {
        FileEntryInfo entry;

        entry.FileName_        = fi.fileName();
        entry.FullPath_        = fi.absoluteFilePath();
        entry.FileSize_        = fi.isDir()
                              ? QString()
                              : QLocale().formattedDataSize(fi.size());

        entry.FilePermissions_ = ConvertPermissionsToString(fi.permissions());      // Replace if you prefer rwxr-xr-x
        entry.DateModified_    = fi.lastModified().toString("yyyy-MM-dd HH:mm:ss");
        entry.Owner_           = fi.owner();

        entry.IsDirectroy_     = fi.isDir();
        entry.IsHidden_        = fi.isHidden();
        entry.IsSymlink_       = fi.isSymLink();

        if(entry.IsDirectroy_)
        {
            entry.FileSize_ = " ";
            entry.FilePermissions_ = "d" + entry.FilePermissions_;
        }

        // Your application probably maps this string to an icon.
        if (fi.isDir())
            entry.FileIcon_ = "folder";
        else if (fi.isSymLink())
            entry.FileIcon_ = "symlink";
        else
            entry.FileIcon_ = fi.suffix().toLower();

        entry.IsSelected_ = false;

        listofFileEntries_.append(entry);
    }
}

QString Controller::ConvertPermissionsToString(QFile::Permissions p)
{
    QString s;
    s += (p & QFile::ReadOwner)  ? 'r' : '-';
    s += (p & QFile::WriteOwner) ? 'w' : '-';
    s += (p & QFile::ExeOwner)   ? 'x' : '-';
    s += (p & QFile::ReadGroup)  ? 'r' : '-';
    s += (p & QFile::WriteGroup) ? 'w' : '-';
    s += (p & QFile::ExeGroup)   ? 'x' : '-';
    s += (p & QFile::ReadOther)  ? 'r' : '-';
    s += (p & QFile::WriteOther) ? 'w' : '-';
    s += (p & QFile::ExeOther)   ? 'x' : '-';
    return s;
}
