#ifndef CONTROLLER_
#define CONTROLLER_

#include <QObject>
#include <QGuiApplication>
#include <QDateTime>
#include <QString>
#include <QStringList>
#include <QList>
#include <QIcon>
#include <QUuid>
#include <QPalette>
#include <QFile>
#include <QDir>
#include <QFileInfo>
#include <QUrl>
#include "DiskInfo.hpp"
#include "FileEntryInfo.hpp"

class Controller : public QObject
{
    Q_OBJECT

public:
    explicit Controller(QGuiApplication* appPtr, QObject *parent = nullptr);

    Q_INVOKABLE void invokeCancel();
    Q_INVOKABLE void invokeExit();
    Q_INVOKABLE QString invokeGetAppVersion();
    Q_INVOKABLE QString invokeGetIcon(QString strIconName);
    Q_INVOKABLE void invokeLoadDirectory(const QString &dirste);
    Q_INVOKABLE void invokeProcessBreadCrumb(const quint32 index);

    Q_PROPERTY (bool IsDarkTheme READ getIsDarkTheme NOTIFY IsDarkThemeChanged)
    bool getIsDarkTheme();

    Q_PROPERTY (QList<DiskInfo> DiskList READ getDiskList NOTIFY DiskListChanged)
    QList<DiskInfo> getDiskList();

    Q_PROPERTY (QList<FileEntryInfo> FileEntryList READ getFileEntryList NOTIFY FileEntryListChanged)
    QList<FileEntryInfo> getFileEntryList();

    Q_PROPERTY (QString CurrentPath READ getCurrentPath WRITE setCurrentPath NOTIFY CurrentPathChanged)
    QString getCurrentPath();
    void setCurrentPath(const QString &str);

    void Initialize();

signals:

    void ThemeChanged();
    void IsDarkThemeChanged();
    void AppVersionChanged();
    void DiskListChanged();
    void FileEntryListChanged();
    void CurrentPathChanged();

    void reloadIconTheme();
    void reloadDiskList();
    void reloadFileEntryList();

private slots:

private:
    void LoadDirectory(const QString &dirste);
    QString ConvertPermissionsToString(QFile::Permissions p);

    QGuiApplication* app;
    QString appVersion_;
    bool isDarkTheme_;
    QString baseIconPath_;
    QString localFile_;
    QList<DiskInfo> listofDisks_;
    QList<FileEntryInfo> listofFileEntries_;
    QString currentPath_;

};

extern Controller* controllerInstance;

#endif
