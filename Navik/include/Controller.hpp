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

    Q_PROPERTY (bool IsDarkTheme READ getIsDarkTheme NOTIFY IsDarkThemeChanged)
    bool getIsDarkTheme();

    Q_PROPERTY (QList<DiskInfo> DiskList READ getDiskList NOTIFY DiskListChanged)
    QList<DiskInfo> getDiskList();

    Q_PROPERTY (QList<FileEntryInfo> FileEntryList READ getFileEntryList NOTIFY FileEntryListChanged)
    QList<FileEntryInfo> getFileEntryList();

    void Initialize();

signals:

    void ThemeChanged();
    void IsDarkThemeChanged();
    void AppVersionChanged();
    void DiskListChanged();
    void FileEntryListChanged();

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

};

extern Controller* controllerInstance;

#endif
